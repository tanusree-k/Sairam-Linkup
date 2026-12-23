// lib/widgets/common/avatar_widget.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../models/models.dart';

class AvatarWidget extends StatelessWidget {
  final String? initials;
  final String? name;
  final String? avatarBase64;
  final double size;
  final double? radius;
  final UserRole? role;
  final Color? color;

  const AvatarWidget({
    super.key,
    this.initials,
    this.name,
    this.avatarBase64,
    this.size = 44,
    this.radius,
    this.role,
    this.color,
  });

  String get _displayInitials {
    if (initials != null && initials!.isNotEmpty) return initials!;
    if (name != null && name!.trim().isNotEmpty) {
      final parts = name!.trim().split(RegExp(r'\s+'));
      if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
      return parts[0][0].toUpperCase();
    }
    return '?';
  }

  double get _actualSize => radius != null ? radius! * 2 : size;

  Color _colorFor() {
    if (color != null) return color!;
    switch (role) {
      case UserRole.staff:
        return AppColors.staffAccent;
      case UserRole.management:
        return AppColors.managementAccent;
      case UserRole.student:
      case null:
        return AppColors.studentAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final bg = _colorFor();
    final s = _actualSize;

    if (avatarBase64 != null && avatarBase64!.isNotEmpty) {
      try {
        final bytes = base64Decode(avatarBase64!);
        return Container(
          width: s,
          height: s,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(s * 0.28),
            border: Border.all(color: AppColors.border, width: 1.2),
            image: DecorationImage(
              image: MemoryImage(bytes),
              fit: BoxFit.cover,
            ),
          ),
        );
      } catch (_) {
        // Fall back to initials if image bytes cannot be decoded
      }
    }

    return Container(
      width: s,
      height: s,
      decoration: BoxDecoration(
        color: bg.withValues(alpha: 0.13),
        borderRadius: BorderRadius.circular(s * 0.28),
        border: Border.all(color: bg.withValues(alpha: 0.26), width: 1.2),
      ),
      alignment: Alignment.center,
      child: Text(
        _displayInitials,
        style: TextStyle(
          color: bg,
          fontWeight: FontWeight.w700,
          fontSize: s * 0.36,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class RoleBadge extends StatelessWidget {
  final UserRole role;

  const RoleBadge({super.key, required this.role});

  Color get _color {
    switch (role) {
      case UserRole.student:
        return AppColors.studentAccent;
      case UserRole.staff:
        return AppColors.staffAccent;
      case UserRole.management:
        return AppColors.managementAccent;
    }
  }

  String get _label {
    switch (role) {
      case UserRole.student:
        return 'Student';
      case UserRole.staff:
        return 'Staff';
      case UserRole.management:
        return 'Management';
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.clayBlue,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _color.withValues(alpha: 0.24)),
      ),
      child: Text(
        _label,
        style: TextStyle(
          color: _color,
          fontSize: 11,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
