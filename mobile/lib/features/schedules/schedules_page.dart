import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_dropdown.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/schedule_tile.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_pill.dart';
import '../../data/models/schedule.dart';
import '../../state/app_scope.dart';
import '../fares/fare_estimate_page.dart';

class SchedulesPage extends StatefulWidget {
  const SchedulesPage({super.key});

  @override
  State<SchedulesPage> createState() => _SchedulesPageState();
}

class _SchedulesPageState extends State<SchedulesPage> {
  int _routeFilter = -1;

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final now = DateTime.now();
    final today = weekdayShort(now);
    final schedules = state.schedules
        .where((schedule) => schedule.isActive)
        .where(
          (schedule) =>
              _routeFilter == -1 || schedule.routeId == _routeFilter,
        )
        .toList()
      ..sort((a, b) {
        final byRoute = a.routeName.compareTo(b.routeName);
        if (byRoute != 0) {
          return byRoute;
        }
        return a.departureTime.compareTo(b.departureTime);
      });

    final todaySchedules = schedules.where((schedule) {
      return schedule.operatingDays.isEmpty ||
          schedule.operatingDays.contains(today) ||
          schedule.operatingDays.length == 7;
    }).length;

    return PageBody(
      onRefresh: state.refresh,
      children: <Widget>[
        InfoBanner(
          tone: BannerTone.info,
          title: 'Departure information',
          message:
              'Published times are demonstration schedules. Operating days and '
              'seasonal changes must be confirmed with the bus operator.',
          icon: Icons.calendar_month_outlined,
        ),
        Gap.md,
        AppDropdown<int>(
          label: 'Filter by route',
          icon: Icons.route_outlined,
          value: _routeFilter,
          items: <DropdownMenuItem<int>>[
            const DropdownMenuItem<int>(
              value: -1,
              child: Text('All published routes'),
            ),
            ...state.routes.map(
              (route) => DropdownMenuItem<int>(
                value: route.id,
                child: Text(
                  route.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
          onChanged: (value) =>
              setState(() => _routeFilter = value ?? -1),
        ),
        Gap.md,
        Row(
          children: <Widget>[
            StatusPill(
              label: pluralize(schedules.length, 'departure'),
              tone: PillTone.navy,
              icon: Icons.schedule_rounded,
            ),
            const SizedBox(width: 7),
            StatusPill(
              label: '$todaySchedules run today',
              tone: todaySchedules > 0 ? PillTone.success : PillTone.neutral,
              icon: Icons.today_rounded,
            ),
            const Spacer(),
            Text(
              '$today · ${formatDate(now)}',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
        ),
        Gap.sm,
        if (schedules.isEmpty)
          EmptyState(
            title: 'No schedules found',
            message: _routeFilter == -1
                ? 'No active departure schedules are currently published.'
                : 'No active departure schedule is published for the selected '
                    'route.',
            icon: Icons.calendar_month_outlined,
            action: _routeFilter == -1
                ? null
                : OutlinedButton.icon(
                    onPressed: () => setState(() => _routeFilter = -1),
                    icon: const Icon(Icons.filter_alt_off_rounded, size: 18),
                    label: const Text('Show all routes'),
                  ),
          )
        else
          ..._buildScheduleGroups(context, schedules),
        Gap.md,
        const SectionHeader(
          title: 'Schedule freshness',
          subtitle:
              'Times are cached for offline viewing. Pull down to refresh the '
              'reference data and check the last synchronization time on the '
              'home screen.',
        ),
      ],
    );
  }

  List<Widget> _buildScheduleGroups(
    BuildContext context,
    List<Schedule> schedules,
  ) {
    final widgets = <Widget>[];
    String? currentRoute;
    for (final schedule in schedules) {
      if (currentRoute != schedule.routeName) {
        currentRoute = schedule.routeName;
        if (widgets.isNotEmpty) {
          widgets.add(const SizedBox(height: 14));
        }
        widgets.add(
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: <Widget>[
                const Icon(
                  Icons.route_rounded,
                  size: 17,
                  color: AppColors.blue,
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    schedule.routeName,
                    style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
                Text(
                  pluralize(
                    schedules
                        .where((item) => item.routeName == schedule.routeName)
                        .length,
                    'departure',
                  ),
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
            ),
          ),
        );
      }
      widgets.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 9),
          child: ScheduleTile(
            schedule: schedule,
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => FareEstimatePage(
                  initialRouteId: schedule.routeId,
                  showAppBar: true,
                ),
              ),
            ),
          ),
        ),
      );
    }
    return widgets;
  }
}
