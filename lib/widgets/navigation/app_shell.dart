// lib/widgets/navigation/app_shell.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common/avatar_widget.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/announcements/announcements_screen.dart';
import '../../screens/opportunities/opportunities_screen.dart';
import '../../screens/department/department_screen.dart';
import '../../screens/events/events_screen.dart';
import '../../screens/people/people_screen.dart';
import '../../screens/chat/chat_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/about/about_screen.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedIndex = 0;

  final List<_NavItem> _navItems = const [
    _NavItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
    _NavItem(icon: Icons.chat_bubble_outline_rounded, activeIcon: Icons.chat_bubble_rounded, label: 'Messages'),
    _NavItem(icon: Icons.school_outlined, activeIcon: Icons.school_rounded, label: 'Department'),
    _NavItem(icon: Icons.people_outline_rounded, activeIcon: Icons.people_rounded, label: 'Directory'),
    _NavItem(icon: Icons.campaign_outlined, activeIcon: Icons.campaign_rounded, label: 'Notices'),
    _NavItem(icon: Icons.event_outlined, activeIcon: Icons.event_rounded, label: 'Events'),
    _NavItem(icon: Icons.work_outline_rounded, activeIcon: Icons.work_rounded, label: 'Careers'),
    _NavItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profile'),
    _NavItem(icon: Icons.info_outline_rounded, activeIcon: Icons.info_rounded, label: 'About'),
  ];

  late final List<Widget> _screens = [
    const HomeScreen(),
    const ChatScreen(),
    const DepartmentScreen(),
    const PeopleScreen(),
    const AnnouncementsScreen(),
    const EventsScreen(),
    const OpportunitiesScreen(),
    const ProfileScreen(),
    const AboutScreen(),
  ];

  static const int _bottomNavCount = 5;

  Color _roleColor(UserRole role) {
    switch (role) {
      case UserRole.student:
        return AppColors.studentAccent;
      case UserRole.staff:
        return AppColors.staffAccent;
      case UserRole.management:
        return AppColors.managementAccent;
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 960;
    final isTablet = width >= 700 && width < 960;
    final isWide = isDesktop || isTablet;
    final demo = context.watch<DemoProvider>();
    final user = demo.activeUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0F172A) : AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(context, user, width, isDark),
            Expanded(
              child: Row(
                children: [
                  if (isDesktop) _buildSidebar(context, isDark),
                  if (isTablet) _buildNavRail(isDark),
                  Expanded(
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1120),
                        child: IndexedStack(
                          index: _selectedIndex,
                          children: _screens,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: isWide ? null : _buildBottomNav(context, isDark),
    );
  }

  Widget _buildTopBar(BuildContext context, UserModel user, double width, bool isDark) {
    final rColor = _roleColor(user.role);
    final surfaceColor = isDark ? const Color(0xFF162032) : AppColors.surface;
    final borderColor = isDark ? const Color(0xFF26354D) : AppColors.border;

    return Container(
      height: 60,
      padding: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border(bottom: BorderSide(color: borderColor)),
      ),
      child: Row(
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [AppColors.primaryDark, AppColors.primary],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Center(
              child: Text(
                'S',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.5,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Text(
            'Sairam LinkUp',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w800,
              color: isDark ? Colors.white : AppColors.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          if (width >= 600) ...[
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : AppColors.clayBlue,
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: borderColor),
              ),
              child: Text(
                user.department.shortName,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: isDark ? const Color(0xFF93C5FD) : AppColors.primaryDark,
                ),
              ),
            ),
          ],
          const Spacer(),
          if (width >= 440) ...[
            InkWell(
              onTap: () => setState(() => _selectedIndex = 7),
              borderRadius: BorderRadius.circular(20),
              child: Container(
                padding: const EdgeInsets.fromLTRB(5, 4, 10, 4),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1E293B) : AppColors.surfaceVariant,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: borderColor),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AvatarWidget(
                      initials: user.initials,
                      avatarBase64: user.avatarBase64,
                      size: 24,
                      role: user.role,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      width >= 680 ? user.name : user.roleLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : AppColors.textPrimary,
                      ),
                    ),
                    if (width >= 680) ...[
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
                        decoration: BoxDecoration(
                          color: AppColors.clayBlue,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          user.roleLabel,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: rColor,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(width: 8),
          ],
          TextButton.icon(
            onPressed: () {
              context.read<DemoProvider>().logout();
            },
            icon: const Icon(Icons.logout_rounded, size: 16, color: AppColors.textSecondary),
            label: Text(
              width >= 500 ? 'Sign out' : '',
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textSecondary,
              ),
            ),
            style: TextButton.styleFrom(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
                side: BorderSide(color: borderColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar(BuildContext context, bool isDark) {
    final surfaceColor = isDark ? const Color(0xFF162032) : AppColors.surface;
    final borderColor = isDark ? const Color(0xFF26354D) : AppColors.border;

    return Container(
      width: 224,
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border(right: BorderSide(color: borderColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            child: Text(
              'CAMPUS',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: isDark ? const Color(0xFF94A3B8) : AppColors.textMuted,
              ),
            ),
          ),
          ...List.generate(7, (i) => _buildSidebarItem(i, _navItems[i], isDark)),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18),
            child: Divider(color: borderColor, height: 1),
          ),
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 4),
            child: Text(
              'ACCOUNT',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: isDark ? const Color(0xFF94A3B8) : AppColors.textMuted,
              ),
            ),
          ),
          ...List.generate(2, (offset) {
            final i = offset + 7;
            return _buildSidebarItem(i, _navItems[i], isDark);
          }),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : AppColors.clayBlue,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  const Icon(Icons.verified_rounded, size: 16, color: AppColors.primaryDark),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Sairam Institute of Technology',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: isDark ? const Color(0xFFE2E8F0) : AppColors.primaryDark,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebarItem(int index, _NavItem item, bool isDark) {
    final isSelected = _selectedIndex == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => setState(() => _selectedIndex = index),
          borderRadius: BorderRadius.circular(10),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: isSelected
                  ? (isDark ? AppColors.primary.withValues(alpha: 0.2) : AppColors.clayBlue)
                  : Colors.transparent,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Row(
              children: [
                Icon(
                  isSelected ? item.activeIcon : item.icon,
                  size: 20,
                  color: isSelected
                      ? (isDark ? AppColors.primaryLight : AppColors.primaryDark)
                      : (isDark ? const Color(0xFF94A3B8) : AppColors.textSecondary),
                ),
                const SizedBox(width: 12),
                Text(
                  item.label,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected
                        ? (isDark ? Colors.white : AppColors.primaryDark)
                        : (isDark ? const Color(0xFFE2E8F0) : AppColors.textPrimary),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavRail(bool isDark) {
    final surfaceColor = isDark ? const Color(0xFF162032) : AppColors.surface;
    final borderColor = isDark ? const Color(0xFF26354D) : AppColors.border;

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border(right: BorderSide(color: borderColor)),
      ),
      child: NavigationRail(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (i) => setState(() => _selectedIndex = i),
        extended: false,
        minWidth: 74,
        labelType: NavigationRailLabelType.all,
        backgroundColor: Colors.transparent,
        destinations: _navItems
            .map((item) => NavigationRailDestination(
                  icon: Icon(item.icon),
                  selectedIcon: Icon(item.activeIcon),
                  label: Text(item.label, style: const TextStyle(fontSize: 10)),
                ))
            .toList(),
      ),
    );
  }

  Widget _buildBottomNav(BuildContext context, bool isDark) {
    final displayIndex = _selectedIndex < _bottomNavCount ? _selectedIndex : _bottomNavCount - 1;
    final surfaceColor = isDark ? const Color(0xFF162032) : AppColors.surface;
    final borderColor = isDark ? const Color(0xFF26354D) : AppColors.border;

    return Container(
      decoration: BoxDecoration(
        color: surfaceColor,
        border: Border(top: BorderSide(color: borderColor)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              ..._navItems
                  .take(4)
                  .toList()
                  .asMap()
                  .entries
                  .map((e) => _buildNavItem(e.key, e.value, e.key == displayIndex, isDark)),
              _buildMoreButton(context, _selectedIndex >= 4, isDark),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, _NavItem item, bool isSelected, bool isDark) {
    return GestureDetector(
      onTap: () => setState(() => _selectedIndex = index),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.primary.withValues(alpha: 0.2) : AppColors.clayBlue)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(
            isSelected ? item.activeIcon : item.icon,
            color: isSelected ? AppColors.primaryDark : AppColors.textMuted,
            size: 22,
          ),
          const SizedBox(height: 3),
          Text(
            item.label,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
              color: isSelected ? AppColors.primaryDark : AppColors.textMuted,
            ),
          ),
        ]),
      ),
    );
  }

  Widget _buildMoreButton(BuildContext context, bool isSelected, bool isDark) {
    return GestureDetector(
      onTap: () => _showMoreMenu(context),
      behavior: HitTestBehavior.opaque,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        decoration: BoxDecoration(
          color: isSelected
              ? (isDark ? AppColors.primary.withValues(alpha: 0.2) : AppColors.clayBlue)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(Icons.more_horiz_rounded, color: isSelected ? AppColors.primaryDark : AppColors.textMuted, size: 22),
          const SizedBox(height: 3),
          Text(
            'More',
            style: TextStyle(
              fontSize: 10.5,
              color: isSelected ? AppColors.primaryDark : AppColors.textMuted,
              fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
        ]),
      ),
    );
  }

  void _showMoreMenu(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF162032) : AppColors.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: AppColors.border, borderRadius: BorderRadius.circular(2)),
                margin: const EdgeInsets.only(bottom: 18),
              ),
            ),
            const Text('More Sections', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
            const SizedBox(height: 14),
            ..._navItems.skip(4).toList().asMap().entries.map((e) {
              final index = e.key + 4;
              return ListTile(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                leading: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(color: AppColors.clayBlue, borderRadius: BorderRadius.circular(10)),
                  child: Icon(e.value.activeIcon, color: AppColors.primaryDark, size: 20),
                ),
                title: Text(e.value.label, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
                trailing: const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted, size: 20),
                onTap: () {
                  Navigator.pop(ctx);
                  setState(() => _selectedIndex = index);
                },
              );
            }),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavItem({required this.icon, required this.activeIcon, required this.label});
}
