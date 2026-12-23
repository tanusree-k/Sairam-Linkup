// lib/screens/profile/profile_screen.dart
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../services/backend_service.dart';
import '../../utils/file_picker_helper.dart';
import '../../widgets/common/clay_card.dart';
import '../../widgets/profile/profile_sections.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final demoProvider = context.watch<DemoProvider>();
    final annProvider = context.watch<AnnouncementProvider>();
    final eventProvider = context.watch<EventProvider>();
    final oppProvider = context.watch<OpportunityProvider>();
    final user = demoProvider.activeUser;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Profile'),
        backgroundColor: AppColors.surface,
        elevation: 0,
        actions: [
          TextButton.icon(
            onPressed: () => _showEditProfileDialog(context, demoProvider, user),
            icon: const Icon(Icons.edit_outlined, size: 17),
            label: const Text('Edit Profile'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ProfileHeaderCard(
              user: user,
              isOwner: true,
              onEditPhoto: () => _handlePhotoUpload(context, demoProvider, user),
              onEditProfile: () => _showEditProfileDialog(context, demoProvider, user),
            ),
            const SizedBox(height: 16),

            // Activity Summary Strip
            Row(
              children: [
                Expanded(
                  child: _buildActivityStat(
                    icon: Icons.bookmark_outline_rounded,
                    count: '${annProvider.bookmarked.length}',
                    label: 'Bookmarks',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActivityStat(
                    icon: Icons.event_available_rounded,
                    count: '${eventProvider.rsvpd.length}',
                    label: 'RSVPs',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActivityStat(
                    icon: Icons.work_outline_rounded,
                    count: '${oppProvider.saved.length}',
                    label: 'Saved Jobs',
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildActivityStat(
                    icon: Icons.verified_outlined,
                    count: '${user.records.length}',
                    label: 'Records',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Enhanced Student / Staff Profile Sections
            ProfileDetailsBody(
              profile: user,
              viewerId: user.id,
              onEditAcademicInfo: () => _showEditProfileDialog(context, demoProvider, user),
              onAddProject: () async {
                final created = await showProjectEditorDialog(context);
                if (created != null) {
                  demoProvider.addOrUpdateProject(created);
                }
              },
              onEditProject: (proj) async {
                final updated = await showProjectEditorDialog(context, existing: proj);
                if (updated != null) {
                  demoProvider.addOrUpdateProject(updated);
                }
              },
              onDeleteProject: (proj) {
                demoProvider.deleteProject(proj.id);
              },
              onAddRecord: () async {
                final created = await showRecordEditorDialog(context);
                if (created != null) {
                  try {
                    demoProvider.addOrUpdateRecord(
                      profileOwnerId: user.id,
                      record: created,
                    );
                  } on PolicyViolationException catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(e.message)),
                      );
                    }
                  }
                }
              },
              onEditRecord: (rec) async {
                final updated = await showRecordEditorDialog(context, existing: rec);
                if (updated != null) {
                  demoProvider.addOrUpdateRecord(
                    profileOwnerId: user.id,
                    record: updated,
                  );
                }
              },
              onDeleteRecord: (rec) {
                demoProvider.deleteRecord(
                  profileOwnerId: user.id,
                  recordId: rec.id,
                );
              },
              onTogglePrivacy: (rec) {
                demoProvider.toggleRecordPrivacy(
                  profileOwnerId: user.id,
                  recordId: rec.id,
                );
              },
            ),
            const SizedBox(height: 16),

            // Permanent Department Policy Notice (No edit/change option)
            ClayCard(
              color: AppColors.clayBlue,
              border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Icon(Icons.lock_outline_rounded, color: AppColors.primaryDark, size: 20),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Department: ${user.department.displayName} (${user.department.shortName})',
                            style: const TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          const Text(
                            'Your department is permanently assigned at registration and cannot be changed.',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Security & Password Card
            ClayCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.lock_reset_rounded, color: AppColors.primaryDark, size: 20),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Password & Security',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                          Text(
                            'Update your account password anytime (minimum 8 characters).',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => _showChangePasswordDialog(context, demoProvider),
                      child: const Text('Change'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Account Session Card
            ClayCard(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.logout_rounded, color: AppColors.error, size: 20),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Account Session',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                          ),
                          Text(
                            'Sign out to switch between Student, Staff, and Management accounts.',
                            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton(
                      onPressed: () => demoProvider.logout(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.error,
                        side: BorderSide(color: AppColors.error.withValues(alpha: 0.4)),
                      ),
                      child: const Text('Sign Out'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 28),
          ],
        ),
      ),
    );
  }

  Future<void> _handlePhotoUpload(
    BuildContext context,
    DemoProvider demoProvider,
    UserModel user,
  ) async {
    final picked = await pickDocumentFile(imagesOnly: true);
    if (picked == null) return;
    if (picked.sizeBytes > BackendService.maxFileBytes) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Profile photo must be under 5 MB.')),
        );
      }
      return;
    }
    demoProvider.updateProfile(avatarBase64: base64Encode(picked.bytes));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Profile picture updated.')),
      );
    }
  }

  Future<void> _showEditProfileDialog(
    BuildContext context,
    DemoProvider demoProvider,
    UserModel user,
  ) async {
    final nameCtrl = TextEditingController(text: user.name);
    final bioCtrl = TextEditingController(text: user.bio ?? '');
    final cgpaCtrl = TextEditingController(text: user.cgpa ?? '');
    final yearCtrl = TextEditingController(text: user.year ?? '3');
    final titleCtrl = TextEditingController(text: user.title ?? '');
    final skillsCtrl = TextEditingController(text: user.skills.join(', '));
    final extraCtrl = TextEditingController(text: user.extracurriculars.join(', '));
    final addInfoCtrl = TextEditingController(text: user.additionalInfo ?? '');
    final expertiseCtrl = TextEditingController(text: user.areasOfExpertise.join(', '));
    final qualCtrl = TextEditingController(text: user.qualifications.join(', '));

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text(
          'Edit Profile Details',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        content: SizedBox(
          width: 460,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 12),
                TextField(
                  enabled: false,
                  controller: TextEditingController(
                    text: '${user.department.displayName} (${user.department.shortName}) — Locked',
                  ),
                  decoration: const InputDecoration(
                    labelText: 'Department (Permanent)',
                    prefixIcon: Icon(Icons.lock_outline_rounded, size: 17),
                  ),
                ),
                const SizedBox(height: 12),
                if (user.role == UserRole.student) ...[
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: yearCtrl,
                          decoration: const InputDecoration(labelText: 'Year of Study'),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextField(
                          controller: cgpaCtrl,
                          decoration: const InputDecoration(
                            labelText: 'CGPA',
                            hintText: 'e.g. 9.10',
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: skillsCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Technical Skills (comma-separated)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: extraCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Extracurricular Activities (comma-separated)',
                    ),
                  ),
                ] else ...[
                  TextField(
                    controller: titleCtrl,
                    decoration: const InputDecoration(labelText: 'Designation'),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: qualCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Qualifications (comma-separated)',
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: expertiseCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Areas of Expertise (comma-separated)',
                    ),
                  ),
                ],
                const SizedBox(height: 12),
                TextField(
                  controller: bioCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(labelText: 'About / Bio'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: addInfoCtrl,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Additional Accomplishments & Information',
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
              List<String> splitCsv(String raw) => raw
                  .split(',')
                  .map((s) => s.trim())
                  .where((s) => s.isNotEmpty)
                  .toList();

              demoProvider.updateProfile(
                name: nameCtrl.text.trim().isNotEmpty ? nameCtrl.text.trim() : user.name,
                year: user.role == UserRole.student ? yearCtrl.text.trim() : null,
                cgpa: user.role == UserRole.student ? cgpaCtrl.text.trim() : null,
                title: user.role != UserRole.student ? titleCtrl.text.trim() : null,
                bio: bioCtrl.text.trim(),
                skills: user.role == UserRole.student ? splitCsv(skillsCtrl.text) : null,
                extracurriculars: user.role == UserRole.student ? splitCsv(extraCtrl.text) : null,
                areasOfExpertise: user.role != UserRole.student ? splitCsv(expertiseCtrl.text) : null,
                qualifications: user.role != UserRole.student ? splitCsv(qualCtrl.text) : null,
                additionalInfo: addInfoCtrl.text.trim(),
              );
              Navigator.pop(ctx);
            },
            child: const Text('Save Changes'),
          ),
        ],
      ),
    );
  }

  Future<void> _showChangePasswordDialog(
    BuildContext context,
    DemoProvider demoProvider,
  ) async {
    final newCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    String? errorText;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          title: const Text('Change Password', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: newCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'New Password',
                    hintText: 'Minimum 8 characters',
                  ),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: confirmCtrl,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: 'Confirm New Password',
                  ),
                ),
                if (errorText != null) ...[
                  const SizedBox(height: 10),
                  Text(errorText!, style: const TextStyle(fontSize: 12, color: AppColors.error)),
                ],
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                try {
                  demoProvider.changePassword(
                    newPassword: newCtrl.text.trim(),
                    confirmPassword: confirmCtrl.text.trim(),
                  );
                  Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Password updated successfully.')),
                  );
                } on PolicyViolationException catch (e) {
                  setState(() => errorText = e.message);
                }
              },
              child: const Text('Update Password'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActivityStat({
    required IconData icon,
    required String count,
    required String label,
  }) {
    return ClayCard(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primaryDark, size: 20),
            const SizedBox(height: 6),
            Text(
              count,
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w500,
                color: AppColors.textMuted,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}
