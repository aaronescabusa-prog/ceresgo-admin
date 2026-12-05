import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/report_card.dart';
import '../../core/widgets/schedule_tile.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_pill.dart';
import '../../data/models/bus_route.dart';
import '../../state/app_scope.dart';
import '../auth/auth_prompt.dart';
import '../fares/fare_estimate_page.dart';

class RouteDetailPage extends StatelessWidget {
  const RouteDetailPage({
    super.key,
    required this.routeId,
    this.initialOriginStopId,
    this.initialDestinationStopId,
  });

  final int routeId;
  final int? initialOriginStopId;
  final int? initialDestinationStopId;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final route = state.routeById(routeId);
    if (route == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Route details')),
        body: const Padding(
          padding: EdgeInsets.all(16),
          child: EmptyState(
            title: 'Route not available',
            message:
                'This route is no longer in the published reference data. '
                'Refresh and try again.',
            icon: Icons.route_outlined,
          ),
        ),
      );
    }
    final schedules = state.schedulesForRoute(route.id);
    final reports = state.reportsForRoute(route.id);
    final isFavorite = state.favoriteRouteIds.contains(route.id);
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(
        title: Text(route.code),
        actions: <Widget>[
          IconButton(
            tooltip: isFavorite ? 'Remove from favorites' : 'Save to favorites',
            onPressed: () async {
              final changed = await state.toggleFavorite(route.id);
              if (!changed && context.mounted) {
                final signedIn = await promptSignIn(
                  context,
                  message: 'Sign in to save ${route.name} to your favorites.',
                );
                if (signedIn && context.mounted) {
                  await state.toggleFavorite(route.id);
                }
              }
            },
            icon: Icon(
              isFavorite
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: isFavorite ? AppColors.amber : null,
            ),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: PageBody(
        onRefresh: state.refresh,
        children: <Widget>[
          _RouteHeader(route: route),
          Gap.md,
          Row(
            children: <Widget>[
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => FareEstimatePage(
                        initialRouteId: route.id,
                        initialOriginStopId:
                            initialOriginStopId ?? route.stops.first.stopId,
                        initialDestinationStopId:
                            initialDestinationStopId ?? route.stops.last.stopId,
                        showAppBar: true,
                      ),
                    ),
                  ),
                  icon: const Icon(Icons.payments_outlined, size: 19),
                  label: const Text('Estimate fare'),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showSchedules(context, route),
                  icon: const Icon(Icons.calendar_month_outlined, size: 19),
                  label: const Text('Schedules'),
                ),
              ),
            ],
          ),
          Gap.lg,
          const SectionHeader(
            title: 'Ordered stops',
            subtitle: 'Published stop sequence and distance from origin',
            icon: Icons.route_rounded,
          ),
          Gap.sm,
          Card(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                children: <Widget>[
                  for (var index = 0; index < route.stops.length; index++)
                    _StopTimelineRow(
                      stop: route.stops[index],
                      index: index,
                      isLast: index == route.stops.length - 1,
                    ),
                ],
              ),
            ),
          ),
          Gap.lg,
          SectionHeader(
            title: 'Departure schedules',
            subtitle: schedules.isEmpty
                ? 'No active schedule is published for this route.'
                : '${pluralize(schedules.length, 'active departure')} published',
            icon: Icons.calendar_month_rounded,
          ),
          Gap.sm,
          if (schedules.isEmpty)
            const EmptyState(
              title: 'No active schedules',
              message:
                  'An administrator has not published an active schedule for '
                  'this route. Check again later.',
              icon: Icons.calendar_month_outlined,
            )
          else
            ...schedules.map(
              (schedule) => Padding(
                padding: const EdgeInsets.only(bottom: 9),
                child: ScheduleTile(
                  schedule: schedule,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => FareEstimatePage(
                        initialRouteId: route.id,
                        initialOriginStopId:
                            initialOriginStopId ?? route.stops.first.stopId,
                        initialDestinationStopId:
                            initialDestinationStopId ?? route.stops.last.stopId,
                        showAppBar: true,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          Gap.lg,
          SectionHeader(
            title: 'Community reports',
            subtitle: 'Not official GPS data · may be delayed or stale',
            icon: Icons.campaign_outlined,
          ),
          Gap.sm,
          if (reports.isEmpty)
            const EmptyState(
              title: 'No reports for this route',
              message:
                  'Passenger sightings and seat reports will appear here after '
                  'they are submitted and moderated.',
              icon: Icons.campaign_outlined,
            )
          else
            ...reports
                .take(4)
                .map(
                  (report) => Padding(
                    padding: const EdgeInsets.only(bottom: 9),
                    child: ReportCard(report: report, now: now),
                  ),
                ),
          Gap.md,
          const InfoBanner(
            tone: BannerTone.demo,
            title: 'Validate before travel',
            message: AppConfig.demoDataNotice,
          ),
        ],
      ),
    );
  }

  void _showSchedules(BuildContext context, BusRoute route) {
    final state = AppScope.read(context);
    final schedules = state.schedulesForRoute(route.id);
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 6, 16, 20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Text(
                  '${route.code} schedules',
                  style: Theme.of(
                    sheetContext,
                  ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: 4),
                Text(
                  'Published departure times for ${route.name}.',
                  style: Theme.of(sheetContext).textTheme.bodySmall,
                ),
                const SizedBox(height: 12),
                if (schedules.isEmpty)
                  const EmptyState(
                    title: 'No active schedules',
                    message:
                        'No active departure schedule is currently published '
                        'for this route.',
                    icon: Icons.calendar_month_outlined,
                  )
                else
                  ...schedules.map(
                    (schedule) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: ScheduleTile(schedule: schedule),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _RouteHeader extends StatelessWidget {
  const _RouteHeader({required this.route});

  final BusRoute route;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[AppColors.navy, Color(0xFF14508C)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              StatusPill(label: route.code, tone: PillTone.gold, dense: true),
              const SizedBox(width: 6),
              StatusPill(
                label: route.status.toLowerCase() == 'active'
                    ? 'Published'
                    : route.status,
                tone: PillTone.success,
                dense: true,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            route.name,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.6,
            ),
          ),
          const SizedBox(height: 6),
          Row(
            children: <Widget>[
              const Icon(
                Icons.place_outlined,
                size: 16,
                color: Color(0xCCFFFFFF),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  '${route.originName}  →  ${route.destinationName}',
                  style: const TextStyle(
                    color: Color(0xE6FFFFFF),
                    fontSize: 12.5,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 7,
            children: <Widget>[
              _HeaderMetric(
                icon: Icons.schedule_rounded,
                label: route.durationLabel,
              ),
              _HeaderMetric(
                icon: Icons.route_rounded,
                label: route.stopCountLabel,
              ),
              if (route.updatedAt != null)
                _HeaderMetric(
                  icon: Icons.update_rounded,
                  label: 'Updated ${formatRelative(route.updatedAt!)}',
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderMetric extends StatelessWidget {
  const _HeaderMetric({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          Icon(icon, size: 13, color: const Color(0xD9FFFFFF)),
          const SizedBox(width: 4),
          Text(
            label,
            style: const TextStyle(
              color: Color(0xE6FFFFFF),
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _StopTimelineRow extends StatelessWidget {
  const _StopTimelineRow({
    required this.stop,
    required this.index,
    required this.isLast,
  });

  final RouteStop stop;
  final int index;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final isFirst = index == 0;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: 30,
          child: Column(
            children: <Widget>[
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isFirst ? AppColors.navy : AppColors.blueSoft,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: isFirst ? AppColors.navy : AppColors.blue,
                    width: 1.5,
                  ),
                ),
                child: Center(
                  child: Text(
                    '${index + 1}',
                    style: TextStyle(
                      color: isFirst ? Colors.white : AppColors.blue,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              if (!isLast)
                Container(width: 2, height: 38, color: AppColors.border),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(top: 1, bottom: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        stop.name,
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    if (isFirst || isLast)
                      StatusPill(
                        label: isFirst ? 'Origin' : 'Destination',
                        tone: isFirst ? PillTone.navy : PillTone.success,
                        dense: true,
                      ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  <String>[
                    if (stop.municipality != null) stop.municipality!,
                    if (stop.distanceFromOriginKm != null)
                      '${stop.distanceFromOriginKm!.toStringAsFixed(0)} km from origin',
                  ].join(' · '),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
