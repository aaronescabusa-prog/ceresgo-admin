import '../models/bus_route.dart';
import '../models/fare.dart';

/// Server-owned fare rules are mirrored locally for offline estimates.
///
/// The estimator never invents an amount: it returns `null` when no approved,
/// effective-dated rule matches the route, ordered stops, and category.
class FareEstimator {
  const FareEstimator();

  FareEstimate? estimate({
    required BusRoute route,
    required int originStopId,
    required int destinationStopId,
    required String category,
    required List<FareRule> rules,
    required DateTime onDate,
    required bool usedCachedData,
    DateTime? lastSyncedAt,
  }) {
    if (!route.isValidTrip(originStopId, destinationStopId)) {
      return null;
    }
    final origin = route.stopById(originStopId);
    final destination = route.stopById(destinationStopId);
    if (origin == null || destination == null) {
      return null;
    }

    final matches = rules
        .where(
          (rule) => rule.matches(
            routeId: route.id,
            originStopId: origin.stopId,
            destinationStopId: destination.stopId,
            category: category,
            onDate: onDate,
            originName: origin.name,
            destinationName: destination.name,
          ),
        )
        .toList()
      ..sort((a, b) {
        final aDate = a.effectiveFrom ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.effectiveFrom ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });

    if (matches.isEmpty) {
      return null;
    }

    return FareEstimate(
      rule: matches.first,
      route: route,
      origin: origin,
      destination: destination,
      category: FareCategory.byCode(category),
      calculatedAt: DateTime.now(),
      usedCachedData: usedCachedData,
      lastSyncedAt: lastSyncedAt,
    );
  }
}
