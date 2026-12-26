// lib/models/models.dart
// All data models for Sairam LinkUp

enum UserRole { student, staff, management }

enum Department {
  cce,
  cse,
  ece,
  me,
  ce,
  it,
  eee;

  String get displayName {
    switch (this) {
      case Department.cce:
        return 'Computer and Communication Engineering';
      case Department.cse:
        return 'Computer Science & Engineering';
      case Department.ece:
        return 'Electronics & Communication Engineering';
      case Department.me:
        return 'Mechanical Engineering';
      case Department.ce:
        return 'Civil Engineering';
      case Department.it:
        return 'Information Technology';
      case Department.eee:
        return 'Electrical Engineering';
    }
  }

  String get shortName {
    switch (this) {
      case Department.cce:
        return 'CCE';
      case Department.cse:
        return 'CSE';
      case Department.ece:
        return 'ECE';
      case Department.me:
        return 'ME';
      case Department.ce:
        return 'CE';
      case Department.it:
        return 'IT';
      case Department.eee:
        return 'EEE';
    }
  }
}

enum AnnouncementCategory {
  academic,
  cultural,
  technical,
  career,
  general,
  exam,
  placement,
  event
}

enum EventCategory {
  workshop,
  cultural,
  technical,
  career,
  sports,
  academic,
  department
}

enum OpportunityType { internship, fullTime, partTime, research }

enum AchievementCategory { achievement, certification, document }

// ── Profile Achievement / Certification / Document Model ─────────────────────
class ProfileRecord {
  final String id;
  final String title;
  final AchievementCategory category;
  final String? issuer;
  final String? dateLabel;
  final String? description;
  final String? fileName;
  final String? mimeType;
  final int sizeBytes;
  final String? base64Data;
  final bool isPublic;
  final DateTime createdAt;

  const ProfileRecord({
    required this.id,
    required this.title,
    required this.category,
    this.issuer,
    this.dateLabel,
    this.description,
    this.fileName,
    this.mimeType,
    this.sizeBytes = 0,
    this.base64Data,
    this.isPublic = true,
    required this.createdAt,
  });

  bool get hasFile => fileName != null && fileName!.isNotEmpty;
  bool get isPdf => (mimeType ?? '').toLowerCase().contains('pdf') ||
      (fileName ?? '').toLowerCase().endsWith('.pdf');
  bool get isImage =>
      (mimeType ?? '').toLowerCase().startsWith('image/') ||
      RegExp(r'\.(png|jpe?g|webp)$', caseSensitive: false)
          .hasMatch(fileName ?? '');

  String get categoryLabel {
    switch (category) {
      case AchievementCategory.achievement:
        return 'Achievement';
      case AchievementCategory.certification:
        return 'Certification';
      case AchievementCategory.document:
        return 'Document';
    }
  }

  String get formattedSize {
    if (sizeBytes <= 0) return '';
    if (sizeBytes < 1024) return '$sizeBytes B';
    if (sizeBytes < 1024 * 1024) {
      return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  ProfileRecord copyWith({
    String? title,
    AchievementCategory? category,
    String? issuer,
    String? dateLabel,
    String? description,
    String? fileName,
    String? mimeType,
    int? sizeBytes,
    String? base64Data,
    bool? isPublic,
    bool clearFile = false,
  }) {
    return ProfileRecord(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      issuer: issuer ?? this.issuer,
      dateLabel: dateLabel ?? this.dateLabel,
      description: description ?? this.description,
      fileName: clearFile ? null : (fileName ?? this.fileName),
      mimeType: clearFile ? null : (mimeType ?? this.mimeType),
      sizeBytes: clearFile ? 0 : (sizeBytes ?? this.sizeBytes),
      base64Data: clearFile ? null : (base64Data ?? this.base64Data),
      isPublic: isPublic ?? this.isPublic,
      createdAt: createdAt,
    );
  }
}

// ── Project / Internship Model ───────────────────────────────────────────────
class ProjectItem {
  final String id;
  final String title;
  final String roleOrType;
  final String duration;
  final String description;

  const ProjectItem({
    required this.id,
    required this.title,
    required this.roleOrType,
    required this.duration,
    required this.description,
  });

  ProjectItem copyWith({
    String? title,
    String? roleOrType,
    String? duration,
    String? description,
  }) {
    return ProjectItem(
      id: id,
      title: title ?? this.title,
      roleOrType: roleOrType ?? this.roleOrType,
      duration: duration ?? this.duration,
      description: description ?? this.description,
    );
  }
}

// ── Chat Message Model ───────────────────────────────────────────────────────
class ChatMessage {
  final String id;
  final String senderId;
  final String recipientId;
  final String text;
  final DateTime sentAt;

  const ChatMessage({
    required this.id,
    required this.senderId,
    required this.recipientId,
    required this.text,
    required this.sentAt,
  });
}

// ── User Model ──────────────────────────────────────────────────────────────
class UserModel {
  final String id;
  final String name;
  final UserRole role;
  final Department department; // Immutable after registration
  final bool departmentLocked;
  final String? year;
  final String? batch;
  final String? studentId;
  final String? registrationNumber;
  final bool mustChangePassword;
  final String? title; // Designation for staff/management
  final String? bio;
  final List<String> skills; // Technical skills (students)
  final String email;
  final String? avatarBase64;
  final String? cgpa;
  final List<String> extracurriculars;
  final String? additionalInfo;
  final List<ProjectItem> projectsAndInternships;
  final List<String> areasOfExpertise; // Staff
  final List<String> qualifications; // Staff
  final List<ProfileRecord> records; // Achievements, Certifications & Documents

  const UserModel({
    required this.id,
    required this.name,
    required this.role,
    required this.department,
    this.departmentLocked = true,
    this.year,
    this.batch,
    this.studentId,
    this.registrationNumber,
    this.mustChangePassword = false,
    this.title,
    this.bio,
    this.skills = const [],
    required this.email,
    this.avatarBase64,
    this.cgpa,
    this.extracurriculars = const [],
    this.additionalInfo,
    this.projectsAndInternships = const [],
    this.areasOfExpertise = const [],
    this.qualifications = const [],
    this.records = const [],
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts[0].isEmpty) return '?';
    if (parts.length >= 2 && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  String get roleLabel {
    switch (role) {
      case UserRole.student:
        return 'Student';
      case UserRole.staff:
        return 'Staff';
      case UserRole.management:
        return 'Management';
    }
  }

  String get subtitle {
    if (role == UserRole.staff) return title ?? 'Faculty · ${department.shortName}';
    if (role == UserRole.management) return title ?? 'Management · ${department.shortName}';
    return 'Year ${year ?? "?"} · ${department.shortName}';
  }

  UserModel copyWith({
    String? name,
    String? year,
    String? batch,
    String? studentId,
    String? registrationNumber,
    bool? mustChangePassword,
    String? title,
    String? bio,
    List<String>? skills,
    String? avatarBase64,
    bool clearAvatar = false,
    String? cgpa,
    List<String>? extracurriculars,
    String? additionalInfo,
    List<ProjectItem>? projectsAndInternships,
    List<String>? areasOfExpertise,
    List<String>? qualifications,
    List<ProfileRecord>? records,
  }) {
    // Department and role are intentionally excluded from copyWith
    // so department remains permanent after signup.
    return UserModel(
      id: id,
      name: name ?? this.name,
      role: role,
      department: department,
      departmentLocked: true,
      year: year ?? this.year,
      batch: batch ?? this.batch,
      studentId: studentId ?? this.studentId,
      registrationNumber: registrationNumber ?? this.registrationNumber,
      mustChangePassword: mustChangePassword ?? this.mustChangePassword,
      title: title ?? this.title,
      bio: bio ?? this.bio,
      skills: skills ?? this.skills,
      email: email,
      avatarBase64: clearAvatar ? null : (avatarBase64 ?? this.avatarBase64),
      cgpa: cgpa ?? this.cgpa,
      extracurriculars: extracurriculars ?? this.extracurriculars,
      additionalInfo: additionalInfo ?? this.additionalInfo,
      projectsAndInternships: projectsAndInternships ?? this.projectsAndInternships,
      areasOfExpertise: areasOfExpertise ?? this.areasOfExpertise,
      qualifications: qualifications ?? this.qualifications,
      records: records ?? this.records,
    );
  }

  Person toPerson() {
    return Person(
      id: id,
      name: name,
      role: role,
      department: department,
      year: year,
      batch: batch,
      studentId: studentId,
      registrationNumber: registrationNumber,
      title: title,
      bio: bio,
      skills: skills,
      email: email,
      avatarBase64: avatarBase64,
      cgpa: cgpa,
      extracurriculars: extracurriculars,
      additionalInfo: additionalInfo,
      projectsAndInternships: projectsAndInternships,
      areasOfExpertise: areasOfExpertise,
      qualifications: qualifications,
      records: records,
    );
  }
}

// ── Announcement Model ───────────────────────────────────────────────────────
class Announcement {
  final String id;
  final String title;
  final String summary;
  final String content;
  final String authorName;
  final String authorDept;
  final AnnouncementCategory category;
  final bool isCollegeWide;
  final Department? targetDept;
  final DateTime postedAt;
  final bool isPinned;

  const Announcement({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    required this.authorName,
    required this.authorDept,
    required this.category,
    required this.isCollegeWide,
    this.targetDept,
    required this.postedAt,
    this.isPinned = false,
  });

  String get categoryLabel {
    switch (category) {
      case AnnouncementCategory.academic:
        return 'Academic';
      case AnnouncementCategory.cultural:
        return 'Cultural';
      case AnnouncementCategory.technical:
        return 'Technical';
      case AnnouncementCategory.career:
        return 'Career';
      case AnnouncementCategory.general:
        return 'General';
      case AnnouncementCategory.exam:
        return 'Exam';
      case AnnouncementCategory.placement:
        return 'Placement';
      case AnnouncementCategory.event:
        return 'Event';
    }
  }
}

// ── Event Model ──────────────────────────────────────────────────────────────
class Event {
  final String id;
  final String title;
  final String description;
  final DateTime date;
  final String time;
  final String venue;
  final String host;
  final EventCategory category;
  final Department? targetDept;
  final bool isCollegeWide;
  final String? registrationLink;

  const Event({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    required this.time,
    required this.venue,
    required this.host,
    required this.category,
    this.targetDept,
    this.isCollegeWide = true,
    this.registrationLink,
  });

  String get categoryLabel {
    switch (category) {
      case EventCategory.workshop:
        return 'Workshop';
      case EventCategory.cultural:
        return 'Cultural';
      case EventCategory.technical:
        return 'Technical';
      case EventCategory.career:
        return 'Career';
      case EventCategory.sports:
        return 'Sports';
      case EventCategory.academic:
        return 'Academic';
      case EventCategory.department:
        return 'Department';
    }
  }
}

// ── Opportunity Model ────────────────────────────────────────────────────────
class Opportunity {
  final String id;
  final String company;
  final String role;
  final OpportunityType type;
  final String description;
  final String eligibility;
  final List<Department> eligibleDepts;
  final String location;
  final String workMode;
  final DateTime deadline;
  final String? packageInfo;
  final String stipend;
  final String? applyUrl;

  const Opportunity({
    required this.id,
    required this.company,
    required this.role,
    required this.type,
    required this.description,
    required this.eligibility,
    required this.eligibleDepts,
    required this.location,
    required this.workMode,
    required this.deadline,
    this.packageInfo,
    this.stipend = '',
    this.applyUrl,
  });

  String get typeLabel {
    switch (type) {
      case OpportunityType.internship:
        return 'Internship';
      case OpportunityType.fullTime:
        return 'Full-time';
      case OpportunityType.partTime:
        return 'Part-time';
      case OpportunityType.research:
        return 'Research';
    }
  }

  bool get isExpired => deadline.isBefore(DateTime.now());
}

// ── Timetable Model ──────────────────────────────────────────────────────────
class TimetableEntry {
  final String day;
  final String time;
  final String subject;
  final String subjectCode;
  final String room;
  final String faculty;
  final Department department;
  final int year;

  const TimetableEntry({
    required this.day,
    required this.time,
    required this.subject,
    required this.subjectCode,
    required this.room,
    required this.faculty,
    required this.department,
    required this.year,
  });
}

// ── Person Model (Directory & Profile View) ──────────────────────────────────
class Person {
  final String id;
  final String name;
  final UserRole role;
  final Department department;
  final String? year;
  final String? batch;
  final String? studentId;
  final String? registrationNumber;
  final String? title;
  final String? bio;
  final List<String> skills;
  final String email;
  final String? avatarBase64;
  final String? cgpa;
  final List<String> extracurriculars;
  final String? additionalInfo;
  final List<ProjectItem> projectsAndInternships;
  final List<String> areasOfExpertise;
  final List<String> qualifications;
  final List<ProfileRecord> records;

  const Person({
    required this.id,
    required this.name,
    required this.role,
    required this.department,
    this.year,
    this.batch,
    this.studentId,
    this.registrationNumber,
    this.title,
    this.bio,
    this.skills = const [],
    required this.email,
    this.avatarBase64,
    this.cgpa,
    this.extracurriculars = const [],
    this.additionalInfo,
    this.projectsAndInternships = const [],
    this.areasOfExpertise = const [],
    this.qualifications = const [],
    this.records = const [],
  });

  String get initials {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty || parts[0].isEmpty) return '?';
    if (parts.length >= 2 && parts[1].isNotEmpty) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return parts[0][0].toUpperCase();
  }

  String get roleLabel {
    switch (role) {
      case UserRole.student:
        return 'Student';
      case UserRole.staff:
        return 'Staff';
      case UserRole.management:
        return 'Management';
    }
  }

  String get subtitle {
    if (role == UserRole.staff) return title ?? 'Faculty · ${department.shortName}';
    if (role == UserRole.management) return title ?? 'Management · ${department.shortName}';
    return 'Year ${year ?? "?"} · ${department.shortName}';
  }

  UserModel toUserModel() {
    return UserModel(
      id: id,
      name: name,
      role: role,
      department: department,
      departmentLocked: true,
      year: year,
      batch: batch,
      studentId: studentId,
      registrationNumber: registrationNumber,
      mustChangePassword: false,
      title: title,
      bio: bio,
      skills: skills,
      email: email,
      avatarBase64: avatarBase64,
      cgpa: cgpa,
      extracurriculars: extracurriculars,
      additionalInfo: additionalInfo,
      projectsAndInternships: projectsAndInternships,
      areasOfExpertise: areasOfExpertise,
      qualifications: qualifications,
      records: records,
    );
  }
}

// ── Department Info Model ────────────────────────────────────────────────────
class DepartmentInfo {
  final Department dept;
  final String description;
  final String established;
  final int studentCount;
  final int facultyCount;
  final List<String> programs;
  final List<String> labs;
  final String hod;

  const DepartmentInfo({
    required this.dept,
    required this.description,
    required this.established,
    required this.studentCount,
    required this.facultyCount,
    required this.programs,
    required this.labs,
    required this.hod,
  });
}
