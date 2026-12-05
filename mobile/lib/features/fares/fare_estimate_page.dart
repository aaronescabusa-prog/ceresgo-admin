import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_dropdown.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_pill.dart';
import '../../data/models/bus_route.dart';
import '../../data/models/fare.dart';
import '../../state/app_scope.dart';

class FareEstimatePage extends StatefulWidget {
  const FareEstimatePage({
    super.key,
    this.initialRouteId,
    this.initialOriginStopId,
    this.initialDestinationStopId,
    this.showAppBar = false,
  });

  final int? initialRouteId;
  final int? initialOriginStopId;
  final int? initialDestinationStopId;
  final bool showAppBar;

  @override
  State<FareEstimatePage> createState() => _FareEstimatePageState();
}

class _FareEstimatePageState extends State<FareEstimatePage> {
  int? _routeId;
  int? _originStopId;
  int? _destinationStopId;
  String _category = 'regular';
  FareEstimate? _result;
  String? _validationMessage;
  bool _hasCalculated = false;
  bool _didInitialize = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitialize) {
      return;
    }
    _didInitialize = true;
    final state = AppScope.of(context);
    final routeId = widget.initialRouteId ??
        (state.routes.isNotEmpty ? state.routes.first.id : null);
    final route = routeId == null ? null : state.routeById(routeId);
    _routeId = route?.id;
    if (route != null && route.stops.isNotEmpty) {
      _originStopId = widget.initialOriginStopId != null &&
              route.containsStop(widget.initialOriginStopId!)
          ? widget.initialOriginStopId
          : route.stops.first.stopId;
      _destinationStopId = widget.initialDestinationStopId != null &&
              route.containsStop(widget.initialDestinationStopId!) &&
              route.indexOfStop(widget.initialDestinationStopId!)! >
                  route.indexOfStop(_originStopId!)!
          ? widget.initialDestinationStopId
          : route.stops.last.stopId;
    }
  }

  void _selectRoute(int? routeId) {
    final state = AppScope.read(context);
    final route = routeId == null ? null : state.routeById(routeId);
    int? origin;
    int? destination;
    if (route != null && route.stops.isNotEmpty) {
      origin = route.stops.first.stopId;
      destination = route.stops.length > 1 ? route.stops.last.stopId : null;
    }
    setState(() {
      _routeId = route?.id;
      _originStopId = origin;
      _destinationStopId = destination;
      _result = null;
      _validationMessage = null;
      _hasCalculated = false;
    });
  }

  void _setOrigin(int? stopId) {
    final state = AppScope.read(context);
    final route = _routeId == null ? null : state.routeById(_routeId!);
    var destination = _destinationStopId;
    if (route != null && stopId != null) {
      final originIndex = route.indexOfStop(stopId);
      final destinationIndex =
          destination == null ? null : route.indexOfStop(destination);
      if (originIndex != null &&
          (destinationIndex == null || destinationIndex <= originIndex)) {
        destination = originIndex < route.stops.length - 1
            ? route.stops.last.stopId
            : null;
      }
    }
    setState(() {
      _originStopId = stopId;
      _destinationStopId = destination;
      _result = null;
      _validationMessage = null;
      _hasCalculated = false;
    });
  }

  void _calculate() {
    final state = AppScope.read(context);
    final route = _routeId == null ? null : state.routeById(_routeId!);
    if (route == null) {
      setState(() {
        _validationMessage = 'Select a published route first.';
        _result = null;
        _hasCalculated = false;
      });
      return;
    }
    if (_originStopId == null || _destinationStopId == null) {
      setState(() {
        _validationMessage = 'Select both an origin and a destination stop.';
        _result = null;
        _hasCalculated = false;
      });
      return;
    }
    if (!route.isValidTrip(_originStopId!, _destinationStopId!)) {
      setState(() {
        _validationMessage =
            'The destination must appear after the origin in the published '
            'stop sequence. Choose a different stop pair.';
        _result = null;
        _hasCalculated = false;
      });
      return;
    }

    final result = state.estimateFare(
      routeId: route.id,
      originStopId: _originStopId!,
      destinationStopId: _destinationStopId!,
      category: _category,
    );
    setState(() {
      _result = result;
      _validationMessage = null;
      _hasCalculated = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final route = _routeId == null ? null : state.routeById(_routeId!);
    final category = FareCategory.byCode(_category);

    final content = PageBody(
      onRefresh: state.refresh,
      children: <Widget>[
        const InfoBanner(
          tone: BannerTone.warning,
          title: 'Approved fare rules only',
          message: AppConfig.fareNotice,
          icon: Icons.verified_outlined,
        ),
        Gap.md,
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                const SectionHeader(
                  title: 'Trip details',
                  subtitle: 'Select a published route, stops, and category',
                  icon: Icons.tune_rounded,
                ),
                const SizedBox(height: 14),
                AppDropdown<int>(
                  label: 'Route',
                  icon: Icons.route_outlined,
                  value: _routeId,
                  hint: 'Select a published route',
                  items: state.routes
                      .map(
                        (item) => DropdownMenuItem<int>(
                          value: item.id,
                          child: Text(
                            '${item.code} · ${item.name}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(growable: false),
                  onChanged: _selectRoute,
                ),
                if (route != null) ...<Widget>[
                  const SizedBox(height: 12),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final stacked = constraints.maxWidth < 460;
                      final origin = AppDropdown<int>(
                        label: 'Origin',
                        icon: Icons.trip_origin_rounded,
                        value: _originStopId,
                        hint: 'Select origin',
                        items: route.stops
                            .map(
                              (stop) => DropdownMenuItem<int>(
                                value: stop.stopId,
                                child: Text(
                                  stop.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            )
                            .toList(growable: false),
                        onChanged: _setOrigin,
                      );
                      final destinationItems = route.stops
                          .where((stop) {
                            final originIndex = _originStopId == null
                                ? -1
                                : route.indexOfStop(_originStopId!) ?? -1;
                            final index = route.indexOfStop(stop.stopId) ?? -1;
                            return originIndex < 0 || index > originIndex;
                          })
                          .map(
                            (stop) => DropdownMenuItem<int>(
                              value: stop.stopId,
                              child: Text(
                                stop.name,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(growable: false);
                      final destination = AppDropdown<int>(
                        label: 'Destination',
                        icon: Icons.place_outlined,
                        value: _destinationStopId,
                        hint: 'Select destination',
                        items: destinationItems,
                        onChanged: (value) => setState(() {
                          _destinationStopId = value;
                          _result = null;
                          _validationMessage = null;
                          _hasCalculated = false;
                        }),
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
                  const SizedBox(height: 14),
                  Text(
                    'Passenger category',
                    style: Theme.of(context).textTheme.labelLarge,
                  ),
                  const SizedBox(height: 7),
                  Wrap(
                    spacing: 7,
                    runSpacing: 7,
                    children: FareCategory.all.map((item) {
                      final selected = _category == item.code;
                      return ChoiceChip(
                        label: Text(item.label),
                        selected: selected,
                        onSelected: (_) => setState(() {
                          _category = item.code;
                          _result = null;
                          _validationMessage = null;
                          _hasCalculated = false;
                        }),
                      );
                    }).toList(growable: false),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    category.description,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
                const SizedBox(height: 16),
                FilledButton.icon(
                  onPressed: route == null ? null : _calculate,
                  icon: const Icon(Icons.calculate_outlined, size: 20),
                  label: const Text('Calculate fare estimate'),
                ),
                if (_validationMessage != null) ...<Widget>[
                  const SizedBox(height: 12),
                  InfoBanner(
                    tone: BannerTone.danger,
                    message: _validationMessage!,
                  ),
                ],
              ],
            ),
          ),
        ),
        Gap.lg,
        if (_result != null)
          _FareResultCard(result: _result!)
        else if (_hasCalculated)
          _UnavailableFareCard(
            route: route,
            category: category,
            originStopId: _originStopId,
            destinationStopId: _destinationStopId,
            lastSyncedAt: state.lastSyncedAt,
          )
        else
          const EmptyState(
            title: 'No estimate yet',
            message:
                'Choose a route, origin, destination, and passenger category, '
                'then calculate. A fare appears only when an approved rule '
                'matches the trip.',
            icon: Icons.payments_outlined,
          ),
        Gap.md,
        InfoBanner(
          tone: BannerTone.demo,
          title: 'Fare data source',
          message:
              '${state.dataSourceLabel}. Data version ${state.dataVersion}. '
              '${state.lastSyncedAt == null ? 'No synchronization time is available.' : 'Last synchronized ${formatDateTime(state.lastSyncedAt!)}.'}',
          icon: Icons.sync_rounded,
        ),
      ],
    );

    if (!widget.showAppBar) {
      return content;
    }
    return Scaffold(
      appBar: AppBar(title: const Text('Fare estimate')),
      body: content,
    );
  }
}

class _FareResultCard extends StatelessWidget {
  const _FareResultCard({required this.result});

  final FareEstimate result;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.successSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.success,
                    size: 21,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Estimated fare',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                      Text(
                        '${result.category.label} · ${result.route.name}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                StatusPill(
                  label: result.usedCachedData ? 'Cached rule' : 'Live API',
                  tone: result.usedCachedData
                      ? PillTone.warning
                      : PillTone.success,
                  icon: result.usedCachedData
                      ? Icons.offline_bolt_outlined
                      : Icons.cloud_done_outlined,
                  dense: true,
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text(
              result.amountLabel,
              style: const TextStyle(
                fontSize: 38,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
                letterSpacing: -1.2,
                height: 1,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${result.origin.name}  →  ${result.destination.name}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 14),
            _FareDetailRow(
              label: 'Base fare',
              value: formatPeso(result.rule.baseFare),
            ),
            _FareDetailRow(
              label: 'Discount',
              value: result.rule.discountAmount <= 0
                  ? 'None'
                  : '− ${formatPeso(result.rule.discountAmount)}',
            ),
            _FareDetailRow(
              label: 'Final fare',
              value: formatPeso(result.rule.finalFare),
              emphasized: true,
            ),
            const Divider(height: 22),
            _FareDetailRow(
              label: 'Effective dates',
              value: result.rule.effectiveLabel,
            ),
            _FareDetailRow(
              label: 'Fare matrix',
              value: result.matrixReference,
            ),
            _FareDetailRow(
              label: 'Calculated',
              value: formatDateTime(result.calculatedAt),
            ),
            const SizedBox(height: 12),
            const InfoBanner(
              tone: BannerTone.info,
              message:
                  'This is an estimate based on the cached approved rule. '
                  'Confirm the amount with the bus operator before travel.',
              icon: Icons.info_outline_rounded,
            ),
          ],
        ),
      ),
    );
  }
}

class _UnavailableFareCard extends StatelessWidget {
  const _UnavailableFareCard({
    required this.route,
    required this.category,
    required this.originStopId,
    required this.destinationStopId,
    required this.lastSyncedAt,
  });

  final BusRoute? route;
  final FareCategory category;
  final int? originStopId;
  final int? destinationStopId;
  final DateTime? lastSyncedAt;

  @override
  Widget build(BuildContext context) {
    final origin = route != null && originStopId != null
        ? route!.stopById(originStopId!)
        : null;
    final destination = route != null && destinationStopId != null
        ? route!.stopById(destinationStopId!)
        : null;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              children: <Widget>[
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: AppColors.warningSoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.help_outline_rounded,
                    color: AppColors.warning,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    'No approved fare available',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'No approved, effective-dated fare rule matched this trip. '
              'CeresGo does not invent an amount. Confirm the fare with the bus '
              'operator before travelling.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            _FareDetailRow(
              label: 'Route',
              value: route?.name ?? 'Not selected',
            ),
            _FareDetailRow(
              label: 'Trip',
              value: origin == null || destination == null
                  ? 'Stop pair not available'
                  : '${origin.name} → ${destination.name}',
            ),
            _FareDetailRow(label: 'Category', value: category.label),
            _FareDetailRow(
              label: 'Last synchronized',
              value: lastSyncedAt == null
                  ? 'Not available'
                  : formatDateTime(lastSyncedAt!),
            ),
            const SizedBox(height: 12),
            const InfoBanner(
              tone: BannerTone.warning,
              message:
                  'Try another stop pair or category, or wait for an '
                  'administrator to publish an approved fare rule.',
            ),
          ],
        ),
      ),
    );
  }
}

class _FareDetailRow extends StatelessWidget {
  const _FareDetailRow({
    required this.label,
    required this.value,
    this.emphasized = false,
  });

  final String label;
  final String value;
  final bool emphasized;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          SizedBox(
            width: 118,
            child: Text(
              label,
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: emphasized ? AppColors.navy : AppColors.text,
                    fontWeight:
                        emphasized ? FontWeight.w700 : FontWeight.w500,
                  ),
            ),
          ),
        ],
      ),
    );
  }
}
