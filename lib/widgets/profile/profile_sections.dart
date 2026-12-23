// lib/widgets/profile/profile_sections.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../models/models.dart';
import '../../services/backend_service.dart';
import '../../utils/file_picker_helper.dart';
import '../common/avatar_widget.dart';
import '../common/clay_card.dart';

/// Shared section header with optional right-side action button.
class ProfileSectionHeader extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget? trailing;

  const ProfileSectionHeader({
    super.key,
    required this.icon,
    required this.title,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: AppColors.clayBlue,
            borderRadius: BorderRadius.circular(9),
          ),
          child: Icon(icon, size: 17, color: AppColors.primaryDark),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// Top summary card for both Student and Staff profiles.
class ProfileHeaderCard extends StatelessWidget {
  final UserModel user;
  final bool isOwner;
  final VoidCallback? onEditPhoto;
  final VoidCallback? onEditProfile;
  final Widget? actionRow;

  const ProfileHeaderCard({
    super.key,
    required this.user,
    required this.isOwner,
    this.onEditPhoto,
    this.onEditProfile,
    this.actionRow,
  });

  @override
  Widget build(BuildContext context) {
    return ClayCard(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  children: [
                    AvatarWidget(
                      name: user.name,
                      avatarBase64: user.avatarBase64,
                      role: user.role,
                      radius: 40,
                    ),
                    if (isOwner && onEditPhoto != null)
                      Positioned(
                        right: -2,
                        bottom: -2,
                        child: Material(
                          color: AppColors.primary,
                          shape: const CircleBorder(
                            side: BorderSide(color: Colors.white, width: 2),
                          ),
                          child: InkWell(
                            onTap: onEditPhoto,
                            customBorder: const CircleBorder(),
                            child: const Padding(
                              padding: EdgeInsets.all(6),
                              child: Icon(
                                Icons.camera_alt_rounded,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 18),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Text(
                            user.name,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                              letterSpacing: -0.2,
                            ),
                          ),
                          RoleBadge(role: user.role),
                        ],
                      ),
                      const SizedBox(height: 6),
                      if (user.role == UserRole.student)
                        Text(
                          'Year ${user.year ?? "—"} · ${user.department.displayName}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        )
                      else
                        Text(
                          '${user.title ?? user.roleLabel} · ${user.department.displayName}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        runSpacing: 6,
                        children: [
                          _metaChip(
                            Icons.lock_outline_rounded,
                            '${user.department.shortName} (Permanent)',
                          ),
                          _metaChip(Icons.email_outlined, user.email),
                          if (user.role == UserRole.student &&
                              user.cgpa != null &&
                              user.cgpa!.trim().isNotEmpty)
                            _metaChip(Icons.grade_outlined, 'CGPA ${user.cgpa}'),
                        ],
                      ),
                    ],
                  ),
                ),
                if (isOwner && onEditProfile != null)
                  IconButton(
                    tooltip: 'Edit Profile Details',
                    onPressed: onEditProfile,
                    icon: const Icon(Icons.edit_outlined, color: AppColors.primaryDark, size: 20),
                  ),
              ],
            ),
            if (user.bio != null && user.bio!.trim().isNotEmpty) ...[
              const SizedBox(height: 16),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.border),
                ),
                child: Text(
                  user.bio!,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textSecondary,
                    height: 1.5,
                  ),
                ),
              ),
            ],
            if (actionRow != null) ...[
              const SizedBox(height: 16),
              actionRow!,
            ],
          ],
        ),
      ),
    );
  }

  Widget _metaChip(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceVariant,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: AppColors.primaryDark),
          const SizedBox(width: 5),
          Flexible(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Renders structured details for Student or Staff profile cleanly.
class ProfileDetailsBody extends StatelessWidget {
  final UserModel profile;
  final String viewerId;
  final VoidCallback? onAddRecord;
  final void Function(ProfileRecord record)? onEditRecord;
  final void Function(ProfileRecord record)? onDeleteRecord;
  final void Function(ProfileRecord record)? onTogglePrivacy;
  final VoidCallback? onAddProject;
  final void Function(ProjectItem project)? onEditProject;
  final void Function(ProjectItem project)? onDeleteProject;
  final VoidCallback? onEditAcademicInfo;

  const ProfileDetailsBody({
    super.key,
    required this.profile,
    required this.viewerId,
    this.onAddRecord,
    this.onEditRecord,
    this.onDeleteRecord,
    this.onTogglePrivacy,
    this.onAddProject,
    this.onEditProject,
    this.onDeleteProject,
    this.onEditAcademicInfo,
  });

  bool get isOwner => viewerId == profile.id;

  @override
  Widget build(BuildContext context) {
    final visibleRecords = BackendService.filterVisibleRecords(
      records: profile.records,
      viewerId: viewerId,
      profileOwnerId: profile.id,
    );
    final achievements = visibleRecords
        .where((r) => r.category == AchievementCategory.achievement)
        .toList();
    final certifications = visibleRecords
        .where((r) =>
            r.category == AchievementCategory.certification ||
            r.category == AchievementCategory.document)
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // 1. Academic / Professional Overview
        _buildOverviewCard(),
        const SizedBox(height: 16),

        // 2. Skills (Student) or Areas of Expertise & Qualifications (Staff)
        if (profile.role == UserRole.student) ...[
          _buildTagListCard(
            icon: Icons.code_rounded,
            title: 'Technical Skills',
            tags: profile.skills,
            emptyText: 'No technical skills added yet.',
            onEdit: isOwner ? onEditAcademicInfo : null,
          ),
          const SizedBox(height: 16),
          _buildProjectsCard(context),
          const SizedBox(height: 16),
        ] else ...[
          _buildBulletListCard(
            icon: Icons.school_outlined,
            title: 'Qualifications',
            items: profile.qualifications,
            emptyText: 'No qualifications listed yet.',
            onEdit: isOwner ? onEditAcademicInfo : null,
          ),
          const SizedBox(height: 16),
          _buildTagListCard(
            icon: Icons.lightbulb_outline_rounded,
            title: 'Areas of Expertise',
            tags: profile.areasOfExpertise.isNotEmpty
                ? profile.areasOfExpertise
                : profile.skills,
            emptyText: 'No areas of expertise added yet.',
            onEdit: isOwner ? onEditAcademicInfo : null,
          ),
          const SizedBox(height: 16),
        ],

        // 3. Achievements (with optional attached documents)
        _buildRecordsCard(
          context: context,
          icon: Icons.emoji_events_outlined,
          title: profile.role == UserRole.student
              ? 'Academic Achievements'
              : 'Achievements & Recognition',
          records: achievements,
          emptyText: 'No achievements recorded yet.',
        ),
        const SizedBox(height: 16),

        // 4. Certifications & Documents (PDF / Image uploads)
        _buildRecordsCard(
          context: context,
          icon: Icons.workspace_premium_outlined,
          title: 'Certifications & Uploaded Documents',
          records: certifications,
          emptyText: 'No certifications or documents uploaded yet.',
        ),

        // 5. Extracurriculars & Additional Info (Student + Additional Info)
        if (profile.role == UserRole.student) ...[
          const SizedBox(height: 16),
          _buildBulletListCard(
            icon: Icons.groups_outlined,
            title: 'Extracurricular Activities',
            items: profile.extracurriculars,
            emptyText: 'No extracurricular activities added yet.',
            onEdit: isOwner ? onEditAcademicInfo : null,
          ),
        ],
        if ((profile.additionalInfo != null &&
                profile.additionalInfo!.trim().isNotEmpty) ||
            isOwner) ...[
          const SizedBox(height: 16),
          ClayCard(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ProfileSectionHeader(
                    icon: Icons.article_outlined,
                    title: 'Additional Accomplishments & Info',
                    trailing: isOwner && onEditAcademicInfo != null
                        ? TextButton.icon(
                            onPressed: onEditAcademicInfo,
                            icon: const Icon(Icons.edit_outlined, size: 15),
                            label: const Text('Edit'),
                          )
                        : null,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    (profile.additionalInfo != null &&
                            profile.additionalInfo!.trim().isNotEmpty)
                        ? profile.additionalInfo!
                        : 'Add additional accomplishments, awards, or notes here.',
                    style: TextStyle(
                      fontSize: 13.5,
                      height: 1.5,
                      color: (profile.additionalInfo != null &&
                              profile.additionalInfo!.trim().isNotEmpty)
                          ? AppColors.textSecondary
                          : AppColors.textMuted,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildOverviewCard() {
    return ClayCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileSectionHeader(
              icon: Icons.badge_outlined,
              title: profile.role == UserRole.student
                  ? 'Academic Profile'
                  : 'Faculty & Department Profile',
              trailing: isOwner && onEditAcademicInfo != null
                  ? TextButton.icon(
                      onPressed: onEditAcademicInfo,
                      icon: const Icon(Icons.edit_outlined, size: 15),
                      label: const Text('Edit'),
                    )
                  : null,
            ),
            const SizedBox(height: 12),
            _infoRow('Full Name', profile.name),
            _infoRow(
              'Department',
              '${profile.department.displayName} (${profile.department.shortName}) · Permanent',
            ),
            if (profile.email.isNotEmpty) _infoRow('Email Address', profile.email),
            if (profile.role == UserRole.student) ...[
              if ((profile.studentId ?? '').isNotEmpty)
                _infoRow('Student ID', profile.studentId!),
              if ((profile.registrationNumber ?? '').isNotEmpty)
                _infoRow('Register No.', profile.registrationNumber!),
              _infoRow('Year of Study', 'Year ${profile.year ?? "—"}'),
              if (profile.batch != null) _infoRow('Batch', profile.batch!),
              _infoRow(
                'CGPA',
                (profile.cgpa != null && profile.cgpa!.trim().isNotEmpty)
                    ? '${profile.cgpa} / 10.0'
                    : 'Not specified',
              ),
            ] else ...[
              _infoRow('Designation', profile.title ?? profile.roleLabel),
            ],
          ],
        ),
      ),
    );
  }

  Widget _infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 128,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagListCard({
    required IconData icon,
    required String title,
    required List<String> tags,
    required String emptyText,
    VoidCallback? onEdit,
  }) {
    return ClayCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileSectionHeader(
              icon: icon,
              title: title,
              trailing: onEdit != null
                  ? TextButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined, size: 15),
                      label: const Text('Edit'),
                    )
                  : null,
            ),
            const SizedBox(height: 12),
            if (tags.isEmpty)
              Text(emptyText, style: const TextStyle(fontSize: 13, color: AppColors.textMuted))
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: tags.map((tag) {
                  return Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: AppColors.clayBlue,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                    ),
                    child: Text(
                      tag,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBulletListCard({
    required IconData icon,
    required String title,
    required List<String> items,
    required String emptyText,
    VoidCallback? onEdit,
  }) {
    return ClayCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileSectionHeader(
              icon: icon,
              title: title,
              trailing: onEdit != null
                  ? TextButton.icon(
                      onPressed: onEdit,
                      icon: const Icon(Icons.edit_outlined, size: 15),
                      label: const Text('Edit'),
                    )
                  : null,
            ),
            const SizedBox(height: 12),
            if (items.isEmpty)
              Text(emptyText, style: const TextStyle(fontSize: 13, color: AppColors.textMuted))
            else
              ...items.map((item) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Padding(
                          padding: EdgeInsets.only(top: 3),
                          child: Icon(Icons.check_circle_outline_rounded, size: 16, color: AppColors.primary),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.textSecondary,
                              height: 1.4,
                            ),
                          ),
                        ),
                      ],
                    ),
                  )),
          ],
        ),
      ),
    );
  }

  Widget _buildProjectsCard(BuildContext context) {
    return ClayCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileSectionHeader(
              icon: Icons.work_outline_rounded,
              title: 'Projects & Internships',
              trailing: isOwner && onAddProject != null
                  ? TextButton.icon(
                      onPressed: onAddProject,
                      icon: const Icon(Icons.add_rounded, size: 16),
                      label: const Text('Add'),
                    )
                  : null,
            ),
            const SizedBox(height: 12),
            if (profile.projectsAndInternships.isEmpty)
              const Text(
                'No projects or internships added yet.',
                style: TextStyle(fontSize: 13, color: AppColors.textMuted),
              )
            else
              ...profile.projectsAndInternships.map((proj) {
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              proj.title,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimary,
                              ),
                            ),
                          ),
                          if (isOwner) ...[
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.edit_outlined, size: 17, color: AppColors.textSecondary),
                              onPressed: onEditProject != null ? () => onEditProject!(proj) : null,
                            ),
                            IconButton(
                              visualDensity: VisualDensity.compact,
                              icon: const Icon(Icons.delete_outline_rounded, size: 17, color: AppColors.error),
                              onPressed: onDeleteProject != null ? () => onDeleteProject!(proj) : null,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${proj.roleOrType}${proj.duration.isNotEmpty ? " · ${proj.duration}" : ""}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primaryDark,
                        ),
                      ),
                      if (proj.description.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          proj.description,
                          style: const TextStyle(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ],
                  ),
                );
              }),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordsCard({
    required BuildContext context,
    required IconData icon,
    required String title,
    required List<ProfileRecord> records,
    required String emptyText,
  }) {
    return ClayCard(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ProfileSectionHeader(
              icon: icon,
              title: title,
              trailing: isOwner && onAddRecord != null
                  ? TextButton.icon(
                      onPressed: onAddRecord,
                      icon: const Icon(Icons.upload_file_rounded, size: 16),
                      label: const Text('Add / Upload'),
                    )
                  : null,
            ),
            const SizedBox(height: 12),
            if (records.isEmpty)
              Text(emptyText, style: const TextStyle(fontSize: 13, color: AppColors.textMuted))
            else
              ...records.map((rec) => _buildRecordItem(context, rec)),
          ],
        ),
      ),
    );
  }

  Widget _buildRecordItem(BuildContext context, ProfileRecord rec) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                          decoration: BoxDecoration(
                            color: AppColors.clayBlue,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            rec.categoryLabel,
                            style: const TextStyle(
                              fontSize: 10.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primaryDark,
                            ),
                          ),
                        ),
                        if (isOwner)
                          InkWell(
                            onTap: onTogglePrivacy != null ? () => onTogglePrivacy!(rec) : null,
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: rec.isPublic ? AppColors.clayGreen : AppColors.surfaceVariant,
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AppColors.border),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    rec.isPublic ? Icons.public_rounded : Icons.lock_outline_rounded,
                                    size: 11,
                                    color: rec.isPublic ? AppColors.success : AppColors.textMuted,
                                  ),
                                  const SizedBox(width: 4),
                                  Text(
                                    rec.isPublic ? 'Campus Visible' : 'Private (Only Me)',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w600,
                                      color: rec.isPublic ? AppColors.success : AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      rec.title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if ((rec.issuer ?? '').isNotEmpty || (rec.dateLabel ?? '').isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(
                        [
                          if ((rec.issuer ?? '').isNotEmpty) rec.issuer!,
                          if ((rec.dateLabel ?? '').isNotEmpty) rec.dateLabel!,
                        ].join(' · '),
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                      ),
                    ],
                  ],
                ),
              ),
              if (isOwner) ...[
                IconButton(
                  tooltip: 'Edit',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.edit_outlined, size: 17, color: AppColors.textSecondary),
                  onPressed: onEditRecord != null ? () => onEditRecord!(rec) : null,
                ),
                IconButton(
                  tooltip: 'Delete',
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.delete_outline_rounded, size: 17, color: AppColors.error),
                  onPressed: onDeleteRecord != null ? () => onDeleteRecord!(rec) : null,
                ),
              ],
            ],
          ),
          if (rec.description != null && rec.description!.trim().isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              rec.description!,
              style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary, height: 1.4),
            ),
          ],
          if (rec.hasFile) ...[
            const SizedBox(height: 10),
            InkWell(
              onTap: () => showDocumentPreviewModal(context, rec),
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      rec.isPdf ? Icons.picture_as_pdf_rounded : Icons.image_outlined,
                      size: 18,
                      color: rec.isPdf ? AppColors.error : AppColors.primaryDark,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        rec.fileName!,
                        style: const TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textPrimary,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    if (rec.formattedSize.isNotEmpty) ...[
                      Text(
                        rec.formattedSize,
                        style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                      ),
                      const SizedBox(width: 8),
                    ],
                    const Text(
                      'View',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.primaryDark,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Modal preview for uploaded PDFs and Images.
void showDocumentPreviewModal(BuildContext context, ProfileRecord rec) {
  showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Row(
        children: [
          Icon(
            rec.isPdf ? Icons.picture_as_pdf_rounded : Icons.image_outlined,
            color: rec.isPdf ? AppColors.error : AppColors.primaryDark,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              rec.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460, maxHeight: 420),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${rec.fileName ?? "Document"}${rec.formattedSize.isNotEmpty ? " · ${rec.formattedSize}" : ""}',
                style: const TextStyle(fontSize: 12.5, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 14),
              if (rec.isImage && rec.base64Data != null && rec.base64Data!.isNotEmpty)
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.memory(
                    base64Decode(rec.base64Data!),
                    fit: BoxFit.contain,
                  ),
                )
              else
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.clayBlue,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        rec.isPdf ? Icons.picture_as_pdf_rounded : Icons.insert_drive_file_outlined,
                        size: 44,
                        color: rec.isPdf ? AppColors.error : AppColors.primaryDark,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        rec.fileName ?? 'Attached Document',
                        style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        rec.isPdf
                            ? 'Verified PDF document attached to profile.'
                            : 'Attached document file.',
                        style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Close'),
        ),
      ],
    ),
  );
}

/// Dialog for adding/editing an Achievement, Certification, or Document with PDF/Image upload.
Future<ProfileRecord?> showRecordEditorDialog(
  BuildContext context, {
  ProfileRecord? existing,
}) async {
  final titleCtrl = TextEditingController(text: existing?.title ?? '');
  final issuerCtrl = TextEditingController(text: existing?.issuer ?? '');
  final dateCtrl = TextEditingController(text: existing?.dateLabel ?? '');
  final descCtrl = TextEditingController(text: existing?.description ?? '');
  AchievementCategory category = existing?.category ?? AchievementCategory.certification;
  bool isPublic = existing?.isPublic ?? true;
  String? fileName = existing?.fileName;
  String? mimeType = existing?.mimeType;
  int sizeBytes = existing?.sizeBytes ?? 0;
  String? base64Data = existing?.base64Data;
  String? fileError;

  return showDialog<ProfileRecord>(
    context: context,
    builder: (ctx) => StatefulBuilder(
      builder: (ctx, setState) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: Text(
            existing == null ? 'Add Achievement / Certification' : 'Edit Entry',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
          ),
          content: SizedBox(
            width: 440,
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  DropdownButtonFormField<AchievementCategory>(
                    value: category,
                    decoration: const InputDecoration(labelText: 'Category'),
                    items: AchievementCategory.values
                        .map((c) => DropdownMenuItem(
                              value: c,
                              child: Text(
                                c == AchievementCategory.achievement
                                    ? 'Achievement'
                                    : c == AchievementCategory.certification
                                        ? 'Certification'
                                        : 'Document',
                              ),
                            ))
                        .toList(),
                    onChanged: (v) {
                      if (v != null) setState(() => category = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Title *',
                      hintText: 'e.g. AWS Certified Cloud Practitioner',
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: issuerCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Issuer / Organization',
                            hintText: 'e.g. Coursera / IEEE',
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: dateCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Date / Year',
                            hintText: 'e.g. Mar 2026',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: descCtrl,
                    maxLines: 2,
                    decoration: const InputDecoration(
                      labelText: 'Details',
                      hintText: 'Brief summary or credential details',
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Supporting Document (PDF or Image)',
                          style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            ElevatedButton.icon(
                              onPressed: () async {
                                final picked = await pickDocumentFile(imagesOnly: false);
                                if (picked == null) return;
                                final lower = picked.fileName.toLowerCase();
                                final validExt = BackendService.allowedExtensions
                                    .any((e) => lower.endsWith(e));
                                if (!validExt || picked.sizeBytes > BackendService.maxFileBytes) {
                                  setState(() {
                                    fileError =
                                        'Allowed formats: PDF, PNG, JPG, WEBP (max 5 MB).';
                                  });
                                  return;
                                }
                                setState(() {
                                  fileError = null;
                                  fileName = picked.fileName;
                                  mimeType = picked.mimeType;
                                  sizeBytes = picked.sizeBytes;
                                  base64Data = base64Encode(picked.bytes);
                                });
                              },
                              icon: const Icon(Icons.upload_file_rounded, size: 16),
                              label: Text(fileName == null ? 'Choose File' : 'Replace File'),
                            ),
                            const SizedBox(width: 10),
                            if (fileName != null)
                              Expanded(
                                child: Text(
                                  fileName!,
                                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                        ),
                        if (fileError != null) ...[
                          const SizedBox(height: 6),
                          Text(
                            fileError!,
                            style: const TextStyle(fontSize: 11.5, color: AppColors.error),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 10),
                  SwitchListTile.adaptive(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(
                      'Visible to authorized campus users',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      isPublic
                          ? 'Students and staff viewing your profile can see this.'
                          : 'Private — hidden from other users.',
                      style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted),
                    ),
                    value: isPublic,
                    activeColor: AppColors.primary,
                    onChanged: (v) => setState(() => isPublic = v),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (titleCtrl.text.trim().isEmpty) return;
                Navigator.pop(
                  ctx,
                  ProfileRecord(
                    id: existing?.id ?? 'rec_${DateTime.now().millisecondsSinceEpoch}',
                    title: titleCtrl.text.trim(),
                    category: category,
                    issuer: issuerCtrl.text.trim(),
                    dateLabel: dateCtrl.text.trim(),
                    description: descCtrl.text.trim(),
                    fileName: fileName,
                    mimeType: mimeType,
                    sizeBytes: sizeBytes,
                    base64Data: base64Data,
                    isPublic: isPublic,
                    createdAt: existing?.createdAt ?? DateTime.now(),
                  ),
                );
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    ),
  );
}

/// Dialog for adding/editing a Project or Internship entry.
Future<ProjectItem?> showProjectEditorDialog(
  BuildContext context, {
  ProjectItem? existing,
}) async {
  final titleCtrl = TextEditingController(text: existing?.title ?? '');
  final roleCtrl = TextEditingController(text: existing?.roleOrType ?? '');
  final durationCtrl = TextEditingController(text: existing?.duration ?? '');
  final descCtrl = TextEditingController(text: existing?.description ?? '');

  return showDialog<ProjectItem>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      title: Text(
        existing == null ? 'Add Project / Internship' : 'Edit Project / Internship',
        style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
      ),
      content: SizedBox(
        width: 420,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Title *',
                  hintText: 'e.g. Smart Campus IoT Monitor',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: roleCtrl,
                decoration: const InputDecoration(
                  labelText: 'Role / Organization',
                  hintText: 'e.g. Software Intern · Zoho Corp',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: durationCtrl,
                decoration: const InputDecoration(
                  labelText: 'Duration / Year',
                  hintText: 'e.g. May 2026 – Jul 2026',
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: descCtrl,
                maxLines: 3,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Key deliverables and technologies used',
                ),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            if (titleCtrl.text.trim().isEmpty) return;
            Navigator.pop(
              ctx,
              ProjectItem(
                id: existing?.id ?? 'prj_${DateTime.now().millisecondsSinceEpoch}',
                title: titleCtrl.text.trim(),
                roleOrType: roleCtrl.text.trim().isNotEmpty ? roleCtrl.text.trim() : 'Project',
                duration: durationCtrl.text.trim(),
                description: descCtrl.text.trim(),
              ),
            );
          },
          child: const Text('Save'),
        ),
      ],
    ),
  );
}
