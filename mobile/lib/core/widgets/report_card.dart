import 'package:flutter/material.dart';

import '../../data/models/bus_report.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'status_pill.dart';

class ReportCard extends StatelessWidget {
  const ReportCard({
    super.key,
    required this.report,
    this.now,
    this.onTap,
  });

  final BusReport report;
  final DateTime? now;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final reference = now ?? DateTime.now();
    final freshness = report.freshnessAt(reference);
    final isStale = freshness == ReportFreshness.stale;
    final icon = report.type == ReportType.seatAvailability
        ? Icons.event_seat_rounded
        : Icons.directions_bus_rounded;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: report.isOfficial
                          ? AppColors.infoSoft
                          : AppColors.blueSoft,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      report.isOfficial ? Icons.satellite_alt_rounded : icon,
                      size: 20,
                      color: report.isOfficial
                          ? AppColors.info
                          : AppColors.blue,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          report.title,
                          style: Theme.of(context).textTheme.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          <String>[
                            report.type.label,
                            if (report.busNumber != null)
                              'Bus ${report.busNumber}',
                          ].join(' · '),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  StatusPill(
                    label: report.status.label,
                    tone: _statusTone(report.status),
                    dense: true,
                  ),
                ],
              ),
              const SizedBox(height: 11),
              Wrap(
                spacing: 6,
                runSpacing: 6,
                children: <Widget>[
                  StatusPill(
                    label: report.source.label,
                    tone: report.isOfficial ? PillTone.info : PillTone.gold,
                    icon: report.isOfficial
                        ? Icons.satellite_alt_rounded
                        : Icons.people_alt_outlined,
                    dense: true,
                  ),
                  StatusPill(
                    label: freshness.label,
                    tone: isStale
                        ? PillTone.danger
                        : freshness == ReportFreshness.aging
                            ? PillTone.warning
                            : PillTone.success,
                    icon: isStale
                        ? Icons.warning_amber_rounded
                        : Icons.verified_outlined,
                    dense: true,
                  ),
                  if (report.type == ReportType.seatAvailability)
                    StatusPill(
                      label: report.seatLabel,
                      tone: report.seatAvailability == 'available'
                          ? PillTone.success
                          : report.seatAvailability == 'limited'
                              ? PillTone.warning
                              : PillTone.danger,
                      dense: true,
                    ),
                ],
              ),
              const SizedBox(height: 10),
              _DetailRow(
                icon: Icons.place_outlined,
                text: report.location,
              ),
              const SizedBox(height: 4),
              _DetailRow(
                icon: Icons.schedule_rounded,
                text:
                    'Reported ${formatRelative(report.reportedAt, now: reference)} · '
                    '${formatShortDateTime(report.reportedAt)}',
              ),
              if (report.notes != null && report.notes!.trim().isNotEmpty) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  report.notes!,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.text,
                      ),
                ),
              ],
              if (isStale) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  'This report is older than the freshness window. Confirm the '
                  'current location or seat availability before travelling.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.danger,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
              if (report.isQueued) ...<Widget>[
                const SizedBox(height: 8),
                Text(
                  'Saved on this device. The report will sync when a writable '
                  'API connection is available.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.warning,
                        fontWeight: FontWeight.w500,
                      ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  PillTone _statusTone(ReportStatus status) {
    switch (status) {
      case ReportStatus.visible:
        return PillTone.success;
      case ReportStatus.pending:
        return PillTone.warning;
      case ReportStatus.stale:
        return PillTone.danger;
      case ReportStatus.hidden:
        return PillTone.neutral;
      case ReportStatus.queued:
        return PillTone.info;
    }
  }
}

class _DetailRow extends StatelessWidget {
  const _DetailRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Icon(icon, size: 14, color: AppColors.textMuted),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ),
      ],
    );
  }
}
