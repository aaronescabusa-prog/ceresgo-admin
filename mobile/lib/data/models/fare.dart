import '../../core/utils/formatters.dart';
import 'bus_route.dart';
import 'json_utils.dart';

class FareCategory {
  const FareCategory({
    required this.code,
    required this.label,
    required this.description,
  });

  final String code;
  final String label;
  final String description;

  static const List<FareCategory> all = <FareCategory>[
    FareCategory(
      code: 'regular',
      label: 'Regular',
      description: 'Standard published fare for the selected trip.',
    ),
    FareCategory(
      code: 'student',
      label: 'Student',
      description:
          'Requires valid student eligibility. Discounts must be confirmed '
          'with the operator.',
    ),
    FareCategory(
      code: 'senior_citizen',
      label: 'Senior citizen',
      description:
          'Requires valid senior-citizen eligibility. Discounts must be '
          'confirmed with the operator.',
    ),
    FareCategory(
      code: 'pwd',
      label: 'PWD',
      description:
          'Requires valid person-with-disability eligibility. Discounts must '
          'be confirmed with the operator.',
    ),
  ];

  static FareCategory byCode(String code) {
    final normalized = code.toLowerCase();
    for (final category in all) {
      if (category.code == normalized ||
          category.code == normalized.replaceAll(' ', '_')) {
        return category;
      }
    }
    return FareCategory(
      code: normalized,
      label: friendlyCategory(normalized),
      description: 'Fare category published by the operator.',
    );
  }
}

class FareRule {
  const FareRule({
    required this.id,
    required this.routeId,
    required this.routeName,
    required this.originName,
    required this.destinationName,
    required this.category,
    required this.baseFare,
    required this.discountAmount,
    required this.finalFare,
    this.originStopId,
    this.destinationStopId,
    this.effectiveFrom,
    this.effectiveUntil,
    this.approvalStatus = 'approved',
    this.sourceReference,
    this.updatedAt,
  });

  final int id;
  final int routeId;
  final String routeName;
  final int? originStopId;
  final int? destinationStopId;
  final String originName;
  final String destinationName;
  final String category;
  final double baseFare;
  final double discountAmount;
  final double finalFare;
  final DateTime? effectiveFrom;
  final DateTime? effectiveUntil;
  final String approvalStatus;
  final String? sourceReference;
  final DateTime? updatedAt;

  factory FareRule.fromJson(Map<String, dynamic> json) {
    return FareRule(
      id: asInt(json['id']),
      routeId: asInt(json['route_id'] ?? json['routeId']),
      routeName: asString(json['route_name'] ?? json['route'], fallback: ''),
      originStopId: asNullableInt(
        json['origin_stop_id'] ?? json['originStopId'],
      ),
      destinationStopId: asNullableInt(
        json['destination_stop_id'] ?? json['destinationStopId'],
      ),
      originName: asString(json['origin'] ?? json['origin_name']),
      destinationName: asString(
        json['destination'] ?? json['destination_name'],
      ),
      category: asString(
        json['category'] ?? json['fare_category'],
        fallback: 'regular',
      ),
      baseFare: asDouble(json['base_fare']),
      discountAmount: asDouble(json['discount_amount']),
      finalFare: asDouble(json['final_fare'] ?? json['amount']),
      effectiveFrom: asDateTime(json['effective_from']),
      effectiveUntil: asDateTime(json['effective_until']),
      approvalStatus: asString(
        json['approval_status'] ?? json['status'],
        fallback: 'approved',
      ),
      sourceReference: asNullableString(
        json['source_reference'] ?? json['matrix_reference'],
      ),
      updatedAt: asDateTime(json['updated_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'route_id': routeId,
      'route_name': routeName,
      'origin_stop_id': originStopId,
      'destination_stop_id': destinationStopId,
      'origin_name': originName,
      'destination_name': destinationName,
      'category': category,
      'base_fare': baseFare,
      'discount_amount': discountAmount,
      'final_fare': finalFare,
      'effective_from': effectiveFrom?.toIso8601String(),
      'effective_until': effectiveUntil?.toIso8601String(),
      'approval_status': approvalStatus,
      'source_reference': sourceReference,
      'updated_at': updatedAt?.toIso8601String(),
    };
  }

  bool get isApproved => approvalStatus.toLowerCase() == 'approved';

  bool isEffectiveOn(DateTime date) {
    if (!isApproved || effectiveFrom == null) {
      return false;
    }
    final day = DateTime(date.year, date.month, date.day);
    final from = DateTime(
      effectiveFrom!.year,
      effectiveFrom!.month,
      effectiveFrom!.day,
    );
    if (day.isBefore(from)) {
      return false;
    }
    if (effectiveUntil == null) {
      return true;
    }
    final until = DateTime(
      effectiveUntil!.year,
      effectiveUntil!.month,
      effectiveUntil!.day,
    );
    return !day.isAfter(until);
  }

  bool matches({
    required int routeId,
    required int originStopId,
    required int destinationStopId,
    required String category,
    required DateTime onDate,
    required String originName,
    required String destinationName,
  }) {
    if (this.routeId != routeId) {
      return false;
    }
    if (this.category.toLowerCase() != category.toLowerCase()) {
      return false;
    }
    if (!isEffectiveOn(onDate)) {
      return false;
    }
    final originMatches = originStopId == this.originStopId ||
        (this.originStopId == null &&
            this.originName.toLowerCase() == originName.toLowerCase());
    final destinationMatches = destinationStopId == this.destinationStopId ||
        (this.destinationStopId == null &&
            this.destinationName.toLowerCase() ==
                destinationName.toLowerCase());
    return originMatches && destinationMatches;
  }

  String get effectiveLabel {
    if (effectiveFrom == null) {
      return 'Effective date not published';
    }
    if (effectiveUntil == null) {
      return 'Effective from ${formatDate(effectiveFrom!)}';
    }
    return '${formatDate(effectiveFrom!)} – ${formatDate(effectiveUntil!)}';
  }

  FareRule copyWith({
    String? approvalStatus,
    double? finalFare,
    double? baseFare,
    double? discountAmount,
    DateTime? effectiveFrom,
    DateTime? effectiveUntil,
    String? sourceReference,
  }) {
    return FareRule(
      id: id,
      routeId: routeId,
      routeName: routeName,
      originStopId: originStopId,
      destinationStopId: destinationStopId,
      originName: originName,
      destinationName: destinationName,
      category: category,
      baseFare: baseFare ?? this.baseFare,
      discountAmount: discountAmount ?? this.discountAmount,
      finalFare: finalFare ?? this.finalFare,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      effectiveUntil: effectiveUntil ?? this.effectiveUntil,
      approvalStatus: approvalStatus ?? this.approvalStatus,
      sourceReference: sourceReference ?? this.sourceReference,
      updatedAt: updatedAt,
    );
  }
}

class FareEstimate {
  const FareEstimate({
    required this.rule,
    required this.route,
    required this.origin,
    required this.destination,
    required this.category,
    required this.calculatedAt,
    required this.usedCachedData,
    this.lastSyncedAt,
  });

  final FareRule rule;
  final BusRoute route;
  final RouteStop origin;
  final RouteStop destination;
  final FareCategory category;
  final DateTime calculatedAt;
  final bool usedCachedData;
  final DateTime? lastSyncedAt;

  double get amount => rule.finalFare;

  String get amountLabel => formatPeso(rule.finalFare);

  String get matrixReference {
    return rule.sourceReference?.trim().isNotEmpty == true
        ? rule.sourceReference!
        : 'Fare matrix #${rule.id}';
  }
}
