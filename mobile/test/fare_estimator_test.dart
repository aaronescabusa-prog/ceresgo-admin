import 'package:ceresgo_mobile/data/demo/demo_data.dart';
import 'package:ceresgo_mobile/data/services/fare_estimator.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const estimator = FareEstimator();
  final now = DateTime(2026, 12, 5, 10);
  final bundle = DemoData.bundle(now: now);
  final route = bundle.routes.firstWhere((item) => item.code == 'RTE-001');

  test('regular fare uses the approved effective rule', () {
    final estimate = estimator.estimate(
      route: route,
      originStopId: route.stops.first.stopId,
      destinationStopId: route.stops.last.stopId,
      category: 'regular',
      rules: bundle.fareRules,
      onDate: now,
      usedCachedData: true,
    );

    expect(estimate, isNotNull);
    expect(estimate!.amount, 82);
    expect(estimate.rule.baseFare, 82);
    expect(estimate.rule.discountAmount, 0);
    expect(estimate.rule.approvalStatus, 'approved');
    expect(estimate.usedCachedData, isTrue);
  });

  test('student category applies the demonstration discount', () {
    final estimate = estimator.estimate(
      route: route,
      originStopId: route.stops.first.stopId,
      destinationStopId: route.stops.last.stopId,
      category: 'student',
      rules: bundle.fareRules,
      onDate: now,
      usedCachedData: true,
    );

    expect(estimate, isNotNull);
    expect(estimate!.rule.baseFare, 82);
    expect(estimate.rule.discountAmount, 16);
    expect(estimate.amount, 66);
  });

  test('same stop is rejected', () {
    final estimate = estimator.estimate(
      route: route,
      originStopId: route.stops.first.stopId,
      destinationStopId: route.stops.first.stopId,
      category: 'regular',
      rules: bundle.fareRules,
      onDate: now,
      usedCachedData: true,
    );

    expect(estimate, isNull);
  });

  test('reverse direction is rejected', () {
    final estimate = estimator.estimate(
      route: route,
      originStopId: route.stops.last.stopId,
      destinationStopId: route.stops.first.stopId,
      category: 'regular',
      rules: bundle.fareRules,
      onDate: now,
      usedCachedData: true,
    );

    expect(estimate, isNull);
  });

  test('no rule is returned outside the effective dates', () {
    final estimate = estimator.estimate(
      route: route,
      originStopId: route.stops.first.stopId,
      destinationStopId: route.stops.last.stopId,
      category: 'regular',
      rules: bundle.fareRules,
      onDate: DateTime(2020, 1, 1),
      usedCachedData: true,
    );

    expect(estimate, isNull);
  });

  test('unknown category never invents a fare', () {
    final estimate = estimator.estimate(
      route: route,
      originStopId: route.stops.first.stopId,
      destinationStopId: route.stops.last.stopId,
      category: 'vip',
      rules: bundle.fareRules,
      onDate: now,
      usedCachedData: true,
    );

    expect(estimate, isNull);
  });

  test('unapproved rules are ignored', () {
    final rules = bundle.fareRules
        .map(
          (rule) => rule.routeId == route.id
              ? rule.copyWith(approvalStatus: 'draft')
              : rule,
        )
        .toList(growable: false);

    final estimate = estimator.estimate(
      route: route,
      originStopId: route.stops.first.stopId,
      destinationStopId: route.stops.last.stopId,
      category: 'regular',
      rules: rules,
      onDate: now,
      usedCachedData: true,
    );

    expect(estimate, isNull);
  });
}
