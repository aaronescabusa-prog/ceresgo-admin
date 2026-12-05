import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_logo.dart';
import '../../state/app_scope.dart';
import '../fares/fare_estimate_page.dart';
import '../home/home_page.dart';
import '../notifications/notifications_page.dart';
import '../profile/profile_page.dart';
import '../reports/bus_reports_page.dart';
import '../routes/route_search_page.dart';
import '../schedules/schedules_page.dart';
import 'app_tab_switcher.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  static const List<String> _titles = <String>[
    'Home',
    'Find route',
    'Schedules',
    'Fare estimate',
    'Bus reports',
  ];

  static const List<String> _subtitles = <String>[
    'Plan your Bohol trip',
    'Search published routes and stops',
    'Published departure times',
    'Check an approved fare rule',
    'Community sightings and seat reports',
  ];

  void _openNotifications() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const NotificationsPage()),
    );
  }

  void _openProfile() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ProfilePage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final unread = state.unreadNotificationCount;

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 70,
        titleSpacing: 16,
        title: _index == 0
            ? const AppLogo()
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    _titles[_index],
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w800,
                          letterSpacing: -0.4,
                        ),
                  ),
                  const SizedBox(height: 1),
                  Text(
                    _subtitles[_index],
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          fontSize: 11.5,
                        ),
                  ),
                ],
              ),
        actions: <Widget>[
          _NotificationButton(unread: unread, onTap: _openNotifications),
          const SizedBox(width: 2),
          _ProfileButton(
            initials: state.currentUser == null
                ? null
                : initialsOf(state.currentUser!.name),
            onTap: _openProfile,
          ),
          const SizedBox(width: 10),
        ],
      ),
      body: AppTabSwitcher(
        index: _index,
        onSelect: (value) => setState(() => _index = value),
        child: IndexedStack(
          index: _index,
          children: const <Widget>[
            HomePage(),
            RouteSearchPage(),
            SchedulesPage(),
            FareEstimatePage(),
            BusReportsPage(),
          ],
        ),
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: AppColors.border)),
        ),
        child: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: (value) => setState(() => _index = value),
          destinations: const <NavigationDestination>[
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.route_outlined),
              selectedIcon: Icon(Icons.route_rounded),
              label: 'Routes',
            ),
            NavigationDestination(
              icon: Icon(Icons.calendar_month_outlined),
              selectedIcon: Icon(Icons.calendar_month_rounded),
              label: 'Schedules',
            ),
            NavigationDestination(
              icon: Icon(Icons.payments_outlined),
              selectedIcon: Icon(Icons.payments_rounded),
              label: 'Fares',
            ),
            NavigationDestination(
              icon: Icon(Icons.campaign_outlined),
              selectedIcon: Icon(Icons.campaign_rounded),
              label: 'Reports',
            ),
          ],
        ),
      ),
    );
  }
}

class _NotificationButton extends StatelessWidget {
  const _NotificationButton({required this.unread, required this.onTap});

  final int unread;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: unread == 0
          ? 'Notifications'
          : '$unread unread notification${unread == 1 ? '' : 's'}',
      icon: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          const Icon(Icons.notifications_none_rounded, size: 25),
          if (unread > 0)
            Positioned(
              right: -5,
              top: -4,
              child: Container(
                constraints: const BoxConstraints(minWidth: 17, minHeight: 17),
                padding: const EdgeInsets.symmetric(horizontal: 4),
                decoration: BoxDecoration(
                  color: AppColors.amber,
                  borderRadius: BorderRadius.circular(9),
                  border: Border.all(color: AppColors.background, width: 1.5),
                ),
                child: Center(
                  child: Text(
                    unread > 9 ? '9+' : '$unread',
                    style: const TextStyle(
                      color: AppColors.navyDeep,
                      fontSize: 9.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _ProfileButton extends StatelessWidget {
  const _ProfileButton({required this.initials, required this.onTap});

  final String? initials;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: initials == null ? 'Sign in or manage profile' : 'Profile',
      icon: Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          color: initials == null ? AppColors.surface : AppColors.navy,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: initials == null ? AppColors.border : AppColors.navy,
          ),
        ),
        child: initials == null
            ? const Icon(
                Icons.person_outline_rounded,
                size: 20,
                color: AppColors.textMuted,
              )
            : Center(
                child: Text(
                  initials!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
      ),
    );
  }
}
