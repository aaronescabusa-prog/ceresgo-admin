import 'package:flutter/material.dart';

import '../../core/utils/formatters.dart';
import '../../core/widgets/app_dropdown.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/route_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_pill.dart';
import '../../data/models/bus_route.dart';
import '../../state/app_scope.dart';
import '../auth/auth_prompt.dart';
import 'route_detail_page.dart';

class RouteSearchPage extends StatefulWidget {
  const RouteSearchPage({super.key});

  @override
  State<RouteSearchPage> createState() => _RouteSearchPageState();
}

class _RouteSearchPageState extends State<RouteSearchPage> {
  final TextEditingController _searchController = TextEditingController();
  String? _originName;
  String? _destinationName;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasFilters =>
      _searchController.text.trim().isNotEmpty ||
      _originName != null ||
      _destinationName != null;

  int? _selectedStopId(BusRoute route, String? stopName) {
    if (stopName == null) {
      return null;
    }
    for (final stop in route.stops) {
      if (stop.name == stopName) {
        return stop.stopId;
      }
    }
    return null;
  }

  List<BusRoute> _filterRoutes(List<BusRoute> routes) {
    final query = _searchController.text.trim().toLowerCase();
    final filtered = routes.where((route) {
      if (query.isNotEmpty) {
        final haystack = <String>[
          route.code,
          route.name,
          route.originName,
          route.destinationName,
          ...route.stops.map((stop) => stop.name),
        ].join(' ').toLowerCase();
        if (!haystack.contains(query)) {
          return false;
        }
      }
      final originIndex = _originName == null
          ? null
          : route.stops.indexWhere((stop) => stop.name == _originName);
      final destinationIndex = _destinationName == null
          ? null
          : route.stops.indexWhere((stop) => stop.name == _destinationName);
      if (_originName != null && originIndex == -1) {
        return false;
      }
      if (_destinationName != null && destinationIndex == -1) {
        return false;
      }
      if (originIndex != null &&
          destinationIndex != null &&
          originIndex >= destinationIndex) {
        return false;
      }
      return true;
    }).toList()..sort((a, b) => a.name.compareTo(b.name));
    return filtered;
  }

  void _reset() {
    _searchController.clear();
    setState(() {
      _originName = null;
      _destinationName = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final routes = _filterRoutes(state.routes);
    final sameStopSelected =
        _originName != null &&
        _destinationName != null &&
        _originName == _destinationName;

    return PageBody(
      onRefresh: state.refresh,
      children: <Widget>[
        const InfoBanner(
          tone: BannerTone.info,
          title: 'Published routes only',
          message:
              'Choose an origin and destination to see routes where the origin '
              'comes before the destination in the published stop order.',
          icon: Icons.alt_route_rounded,
        ),
        Gap.md,
        TextField(
          controller: _searchController,
          onChanged: (_) => setState(() {}),
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: 'Search route, stop, or destination',
            prefixIcon: const Icon(Icons.search_rounded, size: 21),
            suffixIcon: _searchController.text.isEmpty
                ? null
                : IconButton(
                    tooltip: 'Clear search',
                    onPressed: () {
                      _searchController.clear();
                      setState(() {});
                    },
                    icon: const Icon(Icons.close_rounded, size: 19),
                  ),
          ),
        ),
        Gap.sm,
        LayoutBuilder(
          builder: (context, constraints) {
            final stacked = constraints.maxWidth < 460;
            final origin = AppDropdown<String>(
              label: 'Origin',
              icon: Icons.trip_origin_rounded,
              value: _originName,
              hint: 'Any origin',
              items: state.stopNames
                  .map(
                    (name) => DropdownMenuItem<String>(
                      value: name,
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (value) => setState(() => _originName = value),
            );
            final destination = AppDropdown<String>(
              label: 'Destination',
              icon: Icons.place_outlined,
              value: _destinationName,
              hint: 'Any destination',
              items: state.stopNames
                  .map(
                    (name) => DropdownMenuItem<String>(
                      value: name,
                      child: Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  )
                  .toList(growable: false),
              onChanged: (value) => setState(() => _destinationName = value),
            );
            if (stacked) {
              return Column(
                children: <Widget>[
                  origin,
                  const SizedBox(height: 10),
                  destination,
                ],
              );
            }
            return Row(
              children: <Widget>[
                Expanded(child: origin),
                const SizedBox(width: 10),
                Expanded(child: destination),
              ],
            );
          },
        ),
        if (sameStopSelected) ...<Widget>[
          Gap.sm,
          const InfoBanner(
            tone: BannerTone.warning,
            message:
                'Choose different origin and destination stops. A fare or route '
                'match cannot use the same stop twice.',
          ),
        ],
        Gap.md,
        Row(
          children: <Widget>[
            StatusPill(
              label: pluralize(routes.length, 'route'),
              tone: PillTone.navy,
              icon: Icons.route_rounded,
            ),
            const Spacer(),
            if (_hasFilters)
              TextButton.icon(
                onPressed: _reset,
                icon: const Icon(Icons.filter_alt_off_rounded, size: 17),
                label: const Text('Reset'),
              ),
          ],
        ),
        Gap.sm,
        if (routes.isEmpty)
          EmptyState(
            title: 'No matching routes',
            message: sameStopSelected
                ? 'Origin and destination must be different stops on the same '
                      'published route.'
                : 'Try a different route name or clear the origin and '
                      'destination filters.',
            icon: Icons.route_outlined,
            action: _hasFilters
                ? OutlinedButton.icon(
                    onPressed: _reset,
                    icon: const Icon(Icons.filter_alt_off_rounded, size: 18),
                    label: const Text('Clear filters'),
                  )
                : null,
          )
        else
          ...routes.map(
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
                    builder: (_) => RouteDetailPage(
                      routeId: route.id,
                      initialOriginStopId: _selectedStopId(route, _originName),
                      initialDestinationStopId: _selectedStopId(
                        route,
                        _destinationName,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        Gap.md,
        const SectionHeader(
          title: 'How route matching works',
          subtitle:
              'Routes are matched against the ordered stop sequence published '
              'for each route. A route is not suggested when the destination '
              'appears before the origin.',
        ),
      ],
    );
  }
}
