// lib/services/backend_service.dart
import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../models/models.dart';

class PolicyViolationException implements Exception {
  final String message;
  final String code;

  const PolicyViolationException(this.message, {this.code = 'POLICY_VIOLATION'});

  @override
  String toString() => message;
}

/// Authoritative application service enforcing business, privacy, storage,
/// department immutability, and communication rules alongside `/api/*` sync.
class BackendService {
  static const int maxFileBytes = 5 * 1024 * 1024; // 5 MB
  static const Set<String> allowedExtensions = {'.pdf', '.png', '.jpg', '.jpeg', '.webp'};
  static const Set<String> allowedMimeTypes = {
    'application/pdf',
    'image/png',
    'image/jpeg',
    'image/jpg',
    'image/webp',
  };

  /// Rule 2: Department is permanent after registration.
  static void assertDepartmentImmutable(UserModel existing, Department requestedDepartment) {
    if (existing.departmentLocked && existing.department != requestedDepartment) {
      throw const PolicyViolationException(
        'Department is permanent after registration and cannot be changed.',
        code: 'DEPARTMENT_IMMUTABLE',
      );
    }
  }

  /// Department access rule: Only students and staff members belonging to a
  /// department can access that department's details.
  static bool canAccessDepartment(UserModel user, Department targetDepartment) {
    final isStudentOrStaff = user.role == UserRole.student || user.role == UserRole.staff;
    return isStudentOrStaff && user.department == targetDepartment;
  }

  static void assertCanAccessDepartment(UserModel user, Department targetDepartment) {
    if (!canAccessDepartment(user, targetDepartment)) {
      throw PolicyViolationException(
        'Access denied: Only ${targetDepartment.shortName} students and staff members can view this department\'s details.',
        code: 'DEPARTMENT_ACCESS_RESTRICTED',
      );
    }
  }

  /// Rule 3: File storage validation & owner-only write permissions.
  static void validateDocumentUpload({
    required String requesterId,
    required String profileOwnerId,
    required String fileName,
    required String mimeType,
    required int sizeBytes,
  }) {
    if (requesterId != profileOwnerId) {
      throw const PolicyViolationException(
        'Permission denied: Only the profile owner can upload documents.',
        code: 'OWNER_ONLY',
      );
    }

    final lowerName = fileName.toLowerCase();
    final hasValidExt = allowedExtensions.any((ext) => lowerName.endsWith(ext));
    final hasValidMime = allowedMimeTypes.contains(mimeType.toLowerCase());
    if (!hasValidExt || !hasValidMime) {
      throw const PolicyViolationException(
        'Unsupported file format. Please upload a PDF or image (PNG, JPG, WEBP).',
        code: 'INVALID_FILE_TYPE',
      );
    }

    if (sizeBytes <= 0 || sizeBytes > maxFileBytes) {
      throw const PolicyViolationException(
        'File size must be between 1 byte and 5 MB.',
        code: 'INVALID_FILE_SIZE',
      );
    }
  }

  /// Rule 3: Owner-only edit/delete check.
  static void assertRecordOwner({
    required String requesterId,
    required String profileOwnerId,
  }) {
    if (requesterId != profileOwnerId) {
      throw const PolicyViolationException(
        'Permission denied: Only the owner can edit or delete this record.',
        code: 'OWNER_ONLY',
      );
    }
  }

  /// Rule 3 & 4: Privacy filtering for viewing profiles.
  static List<ProfileRecord> filterVisibleRecords({
    required List<ProfileRecord> records,
    required String viewerId,
    required String profileOwnerId,
  }) {
    if (viewerId == profileOwnerId) {
      return List.unmodifiable(records);
    }
    return List.unmodifiable(records.where((r) => r.isPublic));
  }

  /// Rule 5: Strict Student <-> Staff communication rules.
  /// Student <-> Student is strictly forbidden.
  static bool canMessage(UserRole senderRole, UserRole recipientRole) {
    return (senderRole == UserRole.student && recipientRole == UserRole.staff) ||
        (senderRole == UserRole.staff && recipientRole == UserRole.student);
  }

  static void assertCanMessage(UserModel sender, UserModel recipient) {
    if (sender.id == recipient.id) {
      throw const PolicyViolationException(
        'You cannot start a conversation with yourself.',
        code: 'SELF_CHAT_FORBIDDEN',
      );
    }
    if (sender.role == UserRole.student && recipient.role == UserRole.student) {
      throw const PolicyViolationException(
        'Student-to-student messaging is not permitted.',
        code: 'STUDENT_TO_STUDENT_FORBIDDEN',
      );
    }
    if (!canMessage(sender.role, recipient.role)) {
      throw const PolicyViolationException(
        'Direct messaging is restricted to Student ↔ Staff conversations.',
        code: 'CHAT_ROLE_RESTRICTED',
      );
    }
  }

  // Optional non-blocking sync with `/api/*` when running on Web host
  static Uri? _apiUri(String path) {
    if (!kIsWeb) return null;
    try {
      final base = Uri.base;
      if (base.scheme != 'http' && base.scheme != 'https') return null;
      return base.replace(path: path, query: null);
    } catch (_) {
      return null;
    }
  }

  static Future<void> syncSignup(UserModel user) async {
    final uri = _apiUri('/api/auth/signup');
    if (uri == null) return;
    try {
      await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id': user.id,
              'name': user.name,
              'email': user.email,
              'role': user.role.name,
              'department': user.department.name,
              'year': user.year,
              'title': user.title,
              'batch': user.batch,
            }),
          )
          .timeout(const Duration(seconds: 3));
    } catch (_) {
      // Graceful fallback when running standalone/static
    }
  }

  static Future<void> syncProfileUpdate(UserModel user) async {
    final uri = _apiUri('/api/users/${user.id}');
    if (uri == null) return;
    try {
      await http
          .put(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'X-User-Id': user.id,
            },
            body: jsonEncode({
              'name': user.name,
              'bio': user.bio,
              'cgpa': user.cgpa,
              'year': user.year,
              'title': user.title,
              'skills': user.skills,
              'extracurriculars': user.extracurriculars,
              'additionalInfo': user.additionalInfo,
              'areasOfExpertise': user.areasOfExpertise,
              'qualifications': user.qualifications,
              'avatarBase64': user.avatarBase64,
            }),
          )
          .timeout(const Duration(seconds: 3));
    } catch (_) {}
  }

  static Future<void> syncSendMessage(ChatMessage msg, UserModel sender, UserModel recipient) async {
    final uri = _apiUri('/api/messages');
    if (uri == null) return;
    try {
      await http
          .post(
            uri,
            headers: {
              'Content-Type': 'application/json',
              'X-User-Id': sender.id,
            },
            body: jsonEncode({
              'senderId': msg.senderId,
              'recipientId': msg.recipientId,
              'senderRole': sender.role.name,
              'recipientRole': recipient.role.name,
              'text': msg.text,
            }),
          )
          .timeout(const Duration(seconds: 3));
    } catch (_) {}
  }
}
