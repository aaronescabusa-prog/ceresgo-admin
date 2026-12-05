import 'package:flutter/material.dart';

import '../../data/models/bus_route.dart';
import '../theme/app_theme.dart';
import 'status_pill.dart';

class RouteCard extends StatelessWidget {
  const RouteCard({
    super.key,
    required this.route,
    required this.onTap,
    this.isFavorite = false,
    this.onFavorite,
    this.showStopSummary = true,
  });

  final BusRoute route;
  final VoidCallback onTap;
  final bool isFavorite;
  final VoidCallback? onFavorite;
  final bool showStopSummary;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 10, 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            StatusPill(
                              label: route.code,
                              tone: PillTone.navy,
                              dense: true,
                            ),
                            const SizedBox(width: 7),
                            StatusPill(
                              label: route.status.toLowerCase() == 'active'
                                  ? 'Published'
                                  : route.status,
                              tone: route.status.toLowerCase() == 'active'
                                  ? PillTone.success
                                  : PillTone.neutral,
                              dense: true,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          route.name,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                            fontWeight: FontWeight.w700,
                            letterSpacing: -0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (onFavorite != null)
                    IconButton(
                      onPressed: onFavorite,
                      tooltip: isFavorite
                          ? 'Remove from favorites'
                          : 'Save to favorites',
                      visualDensity: VisualDensity.compact,
                      icon: Icon(
                        isFavorite
                            ? Icons.bookmark_rounded
                            : Icons.bookmark_border_rounded,
                        color:
                            isFavorite ? AppColors.amber : AppColors.textMuted,
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: <Widget>[
                  const Icon(
                    Icons.place_outlined,
                    size: 15,
                    color: AppColors.textMuted,
                  ),
                  const SizedBox(width: 5),
                  Expanded(
                    child: Text(
                      '${route.originName}  →  ${route.destinationName}',
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.text,
                            fontWeight: FontWeight.w500,
                          ),
                    ),
                  ),
                ],
              ),
              if (showStopSummary) ...<Widget>[
                const SizedBox(height: 6),
                Text(
                  route.stopSummary,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ],
              const SizedBox(height: 10),
              Wrap(
                spacing: 7,
                runSpacing: 6,
                children: <Widget>[
                  StatusPill(
                    label: route.durationLabel,
                    icon: Icons.schedule_rounded,
                    dense: true,
                  ),
                  StatusPill(
                    label: route.stopCountLabel,
                    icon: Icons.route_rounded,
                    dense: true,
                  ),
                  if (route.stops.isNotEmpty)
                    StatusPill(
                      label: route.stops.last.distanceFromOriginKm == null
                          ? 'Distance not published'
                          : '${route.stops.last.distanceFromOriginKm!.toStringAsFixed(0)} km',
                      icon: Icons.straighten_rounded,
                      dense: true,
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
