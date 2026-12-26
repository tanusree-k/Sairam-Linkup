// lib/widgets/cards/event_card.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../app/theme/app_colors.dart';
import '../../utils/url_opener.dart';
import '../common/clay_card.dart';
import '../common/category_chip.dart';

class EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback? onTap;
  final bool compact;

  const EventCard({super.key, required this.event, this.onTap, this.compact = false});

  @override
  Widget build(BuildContext context) {
    final demo = context.watch<DemoProvider>();
    final isStudent = demo.activeUser.role == UserRole.student;
    final provider = context.watch<EventProvider>();
    final isApplied = provider.isRsvpd(event.id);
    final color = eventCategoryColor(event.category);
    final daysLeft = event.date.difference(DateTime.now()).inDays;

    if (compact) {
      return Container(
        width: 220,
        margin: const EdgeInsets.only(right: 12),
        child: ClayCard(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CategoryBadge(label: event.categoryLabel, color: color, small: true),
                const SizedBox(height: 10),
                Text(event.title, style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.3), maxLines: 2, overflow: TextOverflow.ellipsis),
                const Spacer(),
                Row(children: [
                  Icon(Icons.calendar_today_rounded, size: 12, color: color),
                  const SizedBox(width: 5),
                  Expanded(child: Text(DateFormat('MMM d, yyyy').format(event.date), style: const TextStyle(fontSize: 11.5, color: AppColors.textSecondary, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
                ]),
                const SizedBox(height: 4),
                Row(children: [
                  Icon(Icons.location_on_rounded, size: 12, color: color),
                  const SizedBox(width: 5),
                  Expanded(child: Text(event.venue, style: const TextStyle(fontSize: 11.5, color: AppColors.textMuted), overflow: TextOverflow.ellipsis)),
                ]),
              ],
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ClayCard(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Row(children: [
                      CategoryBadge(label: event.categoryLabel, color: color),
                      const SizedBox(width: 8),
                      if (!event.isCollegeWide)
                        CategoryBadge(label: event.targetDept?.shortName ?? '', color: AppColors.secondary, small: true),
                    ]),
                  ),
                  if (daysLeft >= 0)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: daysLeft <= 3 ? AppColors.error.withOpacity(0.12) : AppColors.success.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        daysLeft == 0 ? 'Today!' : 'In $daysLeft days',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: daysLeft <= 3 ? AppColors.error : AppColors.success,
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Text(event.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 4),
              Text(event.description, style: const TextStyle(fontSize: 13, color: AppColors.textSecondary, height: 1.4), maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 12),
              Row(children: [
                _infoChip(Icons.calendar_today_rounded, DateFormat('EEE, MMM d').format(event.date), color),
                const SizedBox(width: 10),
                _infoChip(Icons.access_time_rounded, event.time, color),
              ]),
              const SizedBox(height: 6),
              Row(children: [
                Expanded(child: _infoChip(Icons.location_on_rounded, event.venue, color)),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () async {
                    if (isStudent) {
                      final link = event.registrationLink;
                      if (!isApplied && link != null && link.isNotEmpty) {
                        await openExternalUrl(link);
                      }
                      provider.toggleRsvp(event.id);
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isApplied
                                  ? 'Application withdrawn for ${event.title}'
                                  : 'Applied for ${event.title}',
                            ),
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    } else {
                      provider.toggleRsvp(event.id);
                    }
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
                    decoration: BoxDecoration(
                      color: isApplied ? AppColors.primary : AppColors.surface,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: isApplied ? AppColors.primary : AppColors.border),
                    ),
                    child: Row(mainAxisSize: MainAxisSize.min, children: [
                      Icon(
                        isApplied
                            ? Icons.check_circle_rounded
                            : (isStudent ? Icons.open_in_new_rounded : Icons.event_available_rounded),
                        size: 14,
                        color: isApplied ? Colors.white : AppColors.primary,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        isStudent
                            ? (isApplied ? 'Applied' : 'Apply')
                            : (isApplied ? 'RSVP\'d' : 'RSVP'),
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: isApplied ? Colors.white : AppColors.primary),
                      ),
                    ]),
                  ),
                ),
              ]),
              const SizedBox(height: 8),
              Text('by ${event.host}', style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _infoChip(IconData icon, String text, Color color) {
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 13, color: color),
      const SizedBox(width: 4),
      Text(text, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
    ]);
  }
}
