import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/announcement_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/report_card.dart';
import '../../core/widgets/route_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_pill.dart';
import '../../state/app_scope.dart';
import '../announcements/announcements_page.dart';
import '../auth/auth_prompt.dart';
import '../routes/route_detail_page.dart';
import '../shell/app_tab_switcher.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final now = DateTime.now();
    final firstName = state.currentUser?.name
        .trim()
        .split(RegExp(r'\s+'))
        .first;

    return PageBody(
      onRefresh: state.refresh,
      children: <Widget>[
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    '${greetingFor(now)}, ${firstName ?? 'traveler'}',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.5,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: <Widget>[
                      StatusPill(
                        label: state.dataSourceLabel,
                        tone: state.isUsingLiveApi
                            ? PillTone.success
                            : PillTone.gold,
                        icon: state.isUsingLiveApi
                            ? Icons.cloud_done_outlined
                            : Icons.science_outlined,
                        dense: true,
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          state.lastSyncedAt == null
                              ? 'Not synchronized yet'
                              : 'Updated ${formatRelative(state.lastSyncedAt!, now: now)}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: state.isRefreshing ? null : () => state.refresh(),
              tooltip: 'Refresh reference data',
              icon: state.isRefreshing
                  ? const SizedBox(
                      width: 19,
                      height: 19,
                      child: CircularProgressIndicator(strokeWidth: 2.2),
                    )
                  : const Icon(Icons.refresh_rounded, size: 21),
            ),
          ],
        ),
        Gap.md,
        _SearchLauncher(onTap: () => AppTabSwitcher.select(context, 1)),
        Gap.md,
        _HeroCard(
          routeCount: state.routes.length,
          onTap: () => AppTabSwitcher.select(context, 1),
        ),
        if (state.syncError != null) ...<Widget>[
          Gap.md,
          InfoBanner(
            tone: BannerTone.warning,
            title: 'Reference data notice',
            message: state.syncError!,
          ),
        ],
        Gap.lg,
        const SectionHeader(
          title: 'Quick actions',
          subtitle: 'Everything you need for the trip',
        ),
        Gap.sm,
        Row(
          children: <Widget>[
            Expanded(
              child: _QuickActionCard(
                icon: Icons.route_rounded,
                label: 'Find route',
                description: 'Published routes & stops',
                color: AppColors.blue,
                onTap: () => AppTabSwitcher.select(context, 1),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.payments_rounded,
                label: 'Fare estimate',
                description: 'Approved rules only',
                color: AppColors.success,
                onTap: () => AppTabSwitcher.select(context, 3),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: <Widget>[
            Expanded(
              child: _QuickActionCard(
                icon: Icons.calendar_month_rounded,
                label: 'Schedules',
                description: 'Departure times',
                color: const Color(0xFF8A6A00),
                onTap: () => AppTabSwitcher.select(context, 2),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: _QuickActionCard(
                icon: Icons.campaign_rounded,
                label: 'Bus reports',
                description: 'Community observations',
                color: AppColors.info,
                onTap: () => AppTabSwitcher.select(context, 4),
              ),
            ),
          ],
        ),
        Gap.lg,
        SectionHeader(
          title: 'Service announcements',
          subtitle: 'Published by administrators',
          actionLabel: 'View all',
          onAction: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const AnnouncementsPage()),
          ),
        ),
        Gap.sm,
        if (state.announcements.isEmpty)
          const EmptyState(
            title: 'No announcements',
            message: 'Published service notices will appear here.',
            icon: Icons.campaign_outlined,
          )
        else
          ...state.announcements
              .take(2)
              .map(
                (announcement) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: AnnouncementCard(
                    announcement: announcement,
                    compact: true,
                    onTap: () => showAnnouncementSheet(context, announcement),
                  ),
                ),
              ),
        Gap.lg,
        SectionHeader(
          title: 'Popular routes',
          subtitle: 'Published sample routes',
          actionLabel: 'Browse all',
          onAction: () => AppTabSwitcher.select(context, 1),
        ),
        Gap.sm,
        ...state.routes
            .take(3)
            .map(
              (route) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: RouteCard(
                  route: route,
                  isFavorite: state.favoriteRouteIds.contains(route.id),
                  onFavorite: () async {
                    final changed = await state.toggleFavorite(route.id);
                    if (!changed && context.mounted) {
                      final signedIn = await promptSignIn(
                        context,
                        message:
                            'Sign in to save ${route.name} to your favorites.',
                      );
                      if (signedIn && context.mounted) {
                        await state.toggleFavorite(route.id);
                      }
                    }
                  },
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => RouteDetailPage(routeId: route.id),
                    ),
                  ),
                ),
              ),
            ),
        Gap.lg,
        SectionHeader(
          title: 'Community reports',
          subtitle: 'Passenger-submitted · not official GPS',
          actionLabel: 'View all',
          onAction: () => AppTabSwitcher.select(context, 4),
        ),
        Gap.sm,
        if (state.publishedReports.isEmpty)
          const EmptyState(
            title: 'No recent reports',
            message:
                'Community sightings and seat reports will appear here after '
                'moderation.',
            icon: Icons.campaign_outlined,
          )
        else
          ...state.publishedReports
              .take(2)
              .map(
                (report) => Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: ReportCard(report: report, now: now),
                ),
              ),
        Gap.md,
        const InfoBanner(
          tone: BannerTone.demo,
          title: 'Demonstration build',
          message: AppConfig.demoDataNotice,
        ),
      ],
    );
  }
}

class _SearchLauncher extends StatelessWidget {
  const _SearchLauncher({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: <Widget>[
              const Icon(Icons.search_rounded, color: AppColors.textMuted),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Search a route, stop, or destination',
                  style: Theme.of(
                    context,
                  ).textTheme.bodyMedium?.copyWith(color: AppColors.textMuted),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                decoration: BoxDecoration(
                  color: AppColors.blueSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Text(
                  'FIND',
                  style: TextStyle(
                    color: AppColors.blue,
                    fontSize: 9.5,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.8,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.routeCount, required this.onTap});

  final int routeCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: <Color>[AppColors.navy, Color(0xFF14508C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: <Widget>[
          Positioned(
            right: -26,
            bottom: -32,
            child: Icon(
              Icons.directions_bus_filled_rounded,
              size: 150,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          Positioned(
            right: 32,
            top: -38,
            child: Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.05),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 9,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '$routeCount PUBLISHED ROUTES',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9.5,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.9,
                        ),
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.place_outlined,
                      color: Color(0xCCFFFFFF),
                      size: 18,
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Bohol',
                      style: TextStyle(
                        color: Color(0xE6FFFFFF),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text(
                  'One island.\nOne simpler trip.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    height: 1.12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 7),
                const Text(
                  'Compare published routes, check schedules, and view an '
                  'approved fare estimate before you travel.',
                  style: TextStyle(
                    color: Color(0xD9FFFFFF),
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: onTap,
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: AppColors.navy,
                    minimumSize: const Size(0, 44),
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                  ),
                  icon: const Icon(Icons.search_rounded, size: 18),
                  label: const Text('Find a route'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _QuickActionCard extends StatelessWidget {
  const _QuickActionCard({
    required this.icon,
    required this.label,
    required this.description,
    required this.color,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String description;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(icon, size: 18, color: color),
              ),
              const SizedBox(height: 9),
              Text(
                label,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 1),
              Text(
                description,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.bodySmall?.copyWith(fontSize: 10.5),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
