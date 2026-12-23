// lib/screens/home/home_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../app/theme/app_colors.dart';
import '../../models/models.dart';
import '../../providers/app_provider.dart';
import '../../widgets/common/clay_card.dart';
import '../../widgets/common/avatar_widget.dart';
import '../../widgets/common/category_chip.dart';
import '../../widgets/cards/announcement_card.dart';
import '../../widgets/cards/event_card.dart';
import '../../widgets/cards/opportunity_card.dart';
import '../announcements/announcement_detail.dart';
import '../events/event_detail.dart';
import '../opportunities/opportunity_detail.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _filterIndex = 0;
  final List<String> _filters = ['All', 'Announcements', 'Events', 'Opportunities'];
  final TextEditingController _searchCtrl = TextEditingController();
  String _searchQuery = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final demo = context.watch<DemoProvider>();
    final user = demo.activeUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark ? const Color(0xFF0B1120) : AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverToBoxAdapter(child: _buildHeroBanner(context, user)),
          SliverToBoxAdapter(child: _buildQuickStats(context)),
          SliverToBoxAdapter(child: _buildSearchBar()),
          const SliverToBoxAdapter(child: SizedBox(height: 14)),
          SliverToBoxAdapter(child: _buildQuickFilters()),
          const SliverToBoxAdapter(child: SizedBox(height: 16)),
          if (_filterIndex == 0 || _filterIndex == 1) ...[
            SliverToBoxAdapter(child: _buildFeaturedCard(context)),
          ],
          if (_filterIndex == 0 || _filterIndex == 2) ...[
            SliverToBoxAdapter(child: _buildUpcomingEvents(context)),
          ],
          if (_filterIndex == 0 || _filterIndex == 3) ...[
            SliverToBoxAdapter(child: _buildRecentOpportunities(context)),
          ],
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 22, 16, 8),
              child: Row(
                children: [
                  const Icon(Icons.dynamic_feed_rounded, size: 18, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    _filterIndex == 0 ? 'Campus Feed' : _filters[_filterIndex],
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppColors.textPrimary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          _buildFeed(context),
          const SliverToBoxAdapter(child: SizedBox(height: 28)),
        ],
      ),
    );
  }

  Widget _buildHeroBanner(BuildContext context, UserModel user) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            colors: [AppColors.primaryDark, AppColors.primary],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: AppColors.primaryDark.withValues(alpha: 0.18),
              blurRadius: 16,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Good ${_greeting()},',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.white.withValues(alpha: 0.8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    user.name,
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      color: Colors.white,
                      letterSpacing: -0.3,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      _heroTag(Icons.verified_user_outlined, user.roleLabel),
                      _heroTag(Icons.school_outlined, user.department.shortName),
                      if (user.year != null)
                        _heroTag(Icons.calendar_today_outlined, 'Year ${user.year}'),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(16),
              ),
              child: AvatarWidget(
                initials: user.initials,
                size: 52,
                color: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _heroTag(IconData icon, String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.22)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: Colors.white),
          const SizedBox(width: 5),
          Text(
            label,
            style: const TextStyle(fontSize: 11.5, color: Colors.white, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickStats(BuildContext context) {
    final annCount = context.watch<AnnouncementProvider>().items.length;
    final eventCount = context.watch<EventProvider>().items.length;
    final oppCount = context.watch<OpportunityProvider>().items.length;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: Row(
        children: [
          Expanded(
            child: _statTile(
              icon: Icons.campaign_rounded,
              value: '$annCount',
              label: 'Notices',
              color: AppColors.primary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _statTile(
              icon: Icons.event_rounded,
              value: '$eventCount',
              label: 'Events',
              color: AppColors.secondary,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: _statTile(
              icon: Icons.work_rounded,
              value: '$oppCount',
              label: 'Openings',
              color: AppColors.success,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statTile({
    required IconData icon,
    required String value,
    required String label,
    required Color color,
  }) {
    return ClayCard(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 17, color: color),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 16,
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
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 0),
      child: TextField(
        controller: _searchCtrl,
        onChanged: (v) => setState(() => _searchQuery = v.toLowerCase()),
        decoration: InputDecoration(
          hintText: 'Search notices, events, placements...',
          prefixIcon: const Icon(Icons.search_rounded, color: AppColors.textMuted, size: 20),
          suffixIcon: _searchQuery.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, color: AppColors.textMuted, size: 18),
                  onPressed: () {
                    _searchCtrl.clear();
                    setState(() => _searchQuery = '');
                  },
                )
              : null,
        ),
      ),
    );
  }

  Widget _buildQuickFilters() {
    return FilterChipRow(
      labels: _filters,
      selectedIndex: _filterIndex,
      onSelected: (i) => setState(() => _filterIndex = i),
    );
  }

  Widget _buildFeaturedCard(BuildContext context) {
    final announcements = context.read<AnnouncementProvider>().items;
    final pinned = announcements.where((a) => a.isPinned).toList();
    if (pinned.isEmpty) return const SizedBox.shrink();
    final featured = pinned.first;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.push_pin_rounded, size: 17, color: AppColors.primary),
              SizedBox(width: 6),
              Text(
                'Featured Notice',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClayCard(
            border: Border.all(color: AppColors.primary.withValues(alpha: 0.25), width: 1.2),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => AnnouncementDetail(announcement: featured)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: AppColors.clayBlue,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.push_pin_rounded, size: 12, color: AppColors.primary),
                          SizedBox(width: 4),
                          Text('Pinned', style: TextStyle(color: AppColors.primary, fontSize: 11, fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Text(_timeAgo(featured.postedAt), style: const TextStyle(fontSize: 12, color: AppColors.textMuted)),
                  ]),
                  const SizedBox(height: 12),
                  Text(
                    featured.title,
                    style: const TextStyle(fontSize: 16.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary, height: 1.3),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    featured.summary,
                    style: const TextStyle(fontSize: 13.5, color: AppColors.textSecondary, height: 1.45),
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 14),
                  Row(children: [
                    AvatarWidget(
                      initials: featured.authorName.isNotEmpty ? featured.authorName[0] : 'A',
                      size: 24,
                      role: UserRole.management,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        featured.authorName,
                        style: const TextStyle(fontSize: 12, color: AppColors.textMuted, fontWeight: FontWeight.w500),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Text(
                      'Read notice →',
                      style: TextStyle(fontSize: 12.5, color: AppColors.primary, fontWeight: FontWeight.w700),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUpcomingEvents(BuildContext context) {
    final events = context.read<EventProvider>().items.take(5).toList();
    if (events.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 0, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(right: 16),
            child: Row(
              children: [
                Icon(Icons.event_note_rounded, size: 17, color: AppColors.primary),
                SizedBox(width: 6),
                Text(
                  'Upcoming Events',
                  style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 158,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: events.length,
              itemBuilder: (ctx, i) => EventCard(
                event: events[i],
                compact: true,
                onTap: () => Navigator.of(ctx).push(MaterialPageRoute(builder: (_) => EventDetail(event: events[i]))),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentOpportunities(BuildContext context) {
    final opps = context.read<OpportunityProvider>().items.take(3).toList();
    if (opps.isEmpty) return const SizedBox.shrink();

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.work_outline_rounded, size: 17, color: AppColors.primary),
              SizedBox(width: 6),
              Text(
                'Recent Opportunities',
                style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700, color: AppColors.textPrimary),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...opps.map((o) => Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: ClayCard(
              onTap: () => Navigator.of(context).push(MaterialPageRoute(builder: (_) => OpportunityDetail(opp: o))),
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Row(children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.clayBlue,
                      borderRadius: BorderRadius.circular(11),
                      border: Border.all(color: AppColors.primary.withValues(alpha: 0.16)),
                    ),
                    child: Center(
                      child: Text(
                        o.company[0],
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.primary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(o.role, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
                        const SizedBox(height: 2),
                        Text('${o.company} · ${o.typeLabel}', style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.clayGreen,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '${o.deadline.difference(DateTime.now()).inDays}d left',
                      style: const TextStyle(fontSize: 11, color: AppColors.success, fontWeight: FontWeight.w700),
                    ),
                  ),
                ]),
              ),
            ),
          )),
        ],
      ),
    );
  }

  Widget _buildFeed(BuildContext context) {
    final announcements = context.watch<AnnouncementProvider>().items;
    final events = context.watch<EventProvider>().items;
    final opps = context.watch<OpportunityProvider>().items;

    final List<_FeedItem> feed = [];
    if (_filterIndex == 0 || _filterIndex == 1) {
      for (final a in announcements) {
        if (_searchQuery.isEmpty || a.title.toLowerCase().contains(_searchQuery) || a.summary.toLowerCase().contains(_searchQuery)) {
          feed.add(_FeedItem(type: 'announcement', data: a));
        }
      }
    }
    if (_filterIndex == 0 || _filterIndex == 2) {
      for (final e in events) {
        if (_searchQuery.isEmpty || e.title.toLowerCase().contains(_searchQuery)) {
          feed.add(_FeedItem(type: 'event', data: e));
        }
      }
    }
    if (_filterIndex == 0 || _filterIndex == 3) {
      for (final o in opps) {
        if (_searchQuery.isEmpty || o.role.toLowerCase().contains(_searchQuery) || o.company.toLowerCase().contains(_searchQuery)) {
          feed.add(_FeedItem(type: 'opportunity', data: o));
        }
      }
    }

    if (feed.isEmpty) {
      return SliverToBoxAdapter(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(36),
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.clayBlue,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: const Icon(Icons.search_off_rounded, size: 36, color: AppColors.primary),
              ),
              const SizedBox(height: 14),
              const Text('No matching items', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: AppColors.textPrimary)),
              const SizedBox(height: 6),
              const Text('Try adjusting your search or filter selection', style: TextStyle(color: AppColors.textMuted)),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  _searchCtrl.clear();
                  setState(() {
                    _searchQuery = '';
                    _filterIndex = 0;
                  });
                },
                child: const Text('Clear filters'),
              ),
            ]),
          ),
        ),
      );
    }

    return SliverList(
      delegate: SliverChildBuilderDelegate((ctx, i) {
        final item = feed[i];
        if (item.type == 'announcement') {
          final a = item.data as Announcement;
          return AnnouncementCard(
            announcement: a,
            onTap: () => Navigator.of(ctx).push(MaterialPageRoute(builder: (_) => AnnouncementDetail(announcement: a))),
          );
        } else if (item.type == 'event') {
          final e = item.data as Event;
          return EventCard(
            event: e,
            onTap: () => Navigator.of(ctx).push(MaterialPageRoute(builder: (_) => EventDetail(event: e))),
          );
        } else {
          final o = item.data as Opportunity;
          return OpportunityCard(
            opp: o,
            onTap: () => Navigator.of(ctx).push(MaterialPageRoute(builder: (_) => OpportunityDetail(opp: o))),
          );
        }
      }, childCount: feed.length),
    );
  }

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Morning';
    if (h < 17) return 'Afternoon';
    return 'Evening';
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

class _FeedItem {
  final String type;
  final dynamic data;
  const _FeedItem({required this.type, required this.data});
}
