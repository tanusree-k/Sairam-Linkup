// lib/widgets/common/category_chip.dart
import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../models/models.dart';

Color categoryColor(AnnouncementCategory cat) {
  switch (cat) {
    case AnnouncementCategory.academic: return AppColors.academic;
    case AnnouncementCategory.cultural: return AppColors.cultural;
    case AnnouncementCategory.technical: return AppColors.technical;
    case AnnouncementCategory.career: return AppColors.career;
    case AnnouncementCategory.placement: return AppColors.secondary;
    case AnnouncementCategory.exam: return AppColors.warning;
    case AnnouncementCategory.event: return AppColors.cultural;
    case AnnouncementCategory.general: return AppColors.general;
  }
}

Color eventCategoryColor(EventCategory cat) {
  switch (cat) {
    case EventCategory.workshop: return AppColors.technical;
    case EventCategory.cultural: return AppColors.cultural;
    case EventCategory.technical: return AppColors.academic;
    case EventCategory.career: return AppColors.career;
    case EventCategory.sports: return AppColors.sports;
    case EventCategory.academic: return AppColors.academic;
    case EventCategory.department: return AppColors.primary;
  }
}

class CategoryBadge extends StatelessWidget {
  final String label;
  final Color color;
  final bool small;

  const CategoryBadge({super.key, required this.label, required this.color, this.small = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: small ? 8 : 10, vertical: small ? 3 : 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3), width: 1),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: small ? 10 : 11,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

class FilterChipRow extends StatelessWidget {
  final List<String> labels;
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<Color>? colors;

  const FilterChipRow({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onSelected,
    this.colors,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: List.generate(labels.length, (i) {
          final isSelected = i == selectedIndex;
          final color = colors != null ? colors![i % colors!.length] : AppColors.primary;
          return Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () => onSelected(i),
                borderRadius: BorderRadius.circular(20),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? color
                        : (isDark ? const Color(0xFF111827) : AppColors.surface),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: isSelected
                          ? color
                          : (isDark ? const Color(0xFF1F2937) : AppColors.border),
                      width: 1,
                    ),
                  ),
                  child: Text(
                    labels[i],
                    style: TextStyle(
                      color: isSelected
                          ? Colors.white
                          : (isDark ? const Color(0xFFD1D5DB) : AppColors.textSecondary),
                      fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                      fontSize: 13,
                    ),
                  ),
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}
