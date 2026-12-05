import 'package:flutter/material.dart';

import '../../core/config/app_config.dart';
import '../../core/theme/app_theme.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/info_banner.dart';
import '../../core/widgets/report_card.dart';
import '../../core/widgets/section_header.dart';
import '../../core/widgets/status_pill.dart';
import '../../data/models/bus_report.dart';
import '../../state/app_scope.dart';
import '../auth/auth_prompt.dart';
import 'submit_report_page.dart';

enum _ReportFilter { all, sightings, seats, official }

class BusReportsPage extends StatefulWidget {
  const BusReportsPage({super.key});

  @override
  State<BusReportsPage> createState() => _BusReportsPageState();
}

class _BusReportsPageState extends State<BusReportsPage> {
  _ReportFilter _filter = _ReportFilter.all;

  List<BusReport> _applyFilter(List<BusReport> reports) {
    switch (_filter) {
      case _ReportFilter.all:
        return reports;
      case _ReportFilter.sightings:
        return reports
            .where((report) => report.type == ReportType.sighting)
            .toList(growable: false);
      case _ReportFilter.seats:
        return reports
            .where((report) => report.type == ReportType.seatAvailability)
            .toList(growable: false);
      case _ReportFilter.official:
        return reports
            .where((report) => report.source == ReportSource.official)
            .toList(growable: false);
    }
  }

  Future<void> _submitReport(BuildContext context) async {
    final state = AppScope.read(context);
    if (!state.isSignedIn) {
      final signedIn = await promptSignIn(
        context,
        message:
            'Sign in to submit a timestamped bus sighting or seat report. '
            'Reports are labelled as community-submitted.',
      );
      if (!signedIn || !context.mounted) {
        return;
      }
    }
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => const SubmitReportPage()));
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final now = DateTime.now();
    final allReports = state.reports;
    final reports = _applyFilter(allReports);

    return PageBody(
      onRefresh: state.refresh,
      children: <Widget>[
        const InfoBanner(
          tone: BannerTone.info,
          title: 'Community reports are not official GPS',
          message: AppConfig.communityReportNotice,
          icon: Icons.campaign_outlined,
        ),
        Gap.md,
        Row(
          children: <Widget>[
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _submitReport(context),
                icon: const Icon(Icons.add_location_alt_outlined, size: 19),
                label: const Text('Submit a report'),
              ),
            ),
            if (state.queuedReportCount > 0) ...<Widget>[
              const SizedBox(width: 9),
              StatusPill(
                label: '${state.queuedReportCount} queued',
                tone: PillTone.warning,
                icon: Icons.cloud_upload_outlined,
              ),
            ],
          ],
        ),
        if (state.queuedReportCount > 0) ...<Widget>[
          Gap.sm,
          InfoBanner(
            tone: BannerTone.warning,
            title: 'Offline queue',
            message: state.isUsingLiveApi
                ? 'Queued reports are retried against the API when you '
                      'synchronize. Failed attempts stay on this device.'
                : 'Reports are saved on this device with a unique local ID. '
                      'This demonstration build has no writable report API, so '
                      'they remain queued.',
            action: TextButton.icon(
              onPressed: () async {
                await state.syncQueuedReports();
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        state.queuedReportCount == 0
                            ? 'Queued reports synchronized.'
                            : '${state.queuedReportCount} report(s) are still '
                                  'waiting for a writable API connection.',
                      ),
                    ),
                  );
                }
              },
              icon: const Icon(Icons.sync_rounded, size: 17),
              label: const Text('Retry sync'),
            ),
          ),
        ],
        Gap.md,
        Wrap(
          spacing: 7,
          runSpacing: 7,
          children: <Widget>[
            _FilterChip(
              label: 'All',
              count: allReports.length,
              selected: _filter == _ReportFilter.all,
              onTap: () => setState(() => _filter = _ReportFilter.all),
            ),
            _FilterChip(
              label: 'Sightings',
              count: allReports
                  .where((report) => report.type == ReportType.sighting)
                  .length,
              selected: _filter == _ReportFilter.sightings,
              onTap: () => setState(() => _filter = _ReportFilter.sightings),
            ),
            _FilterChip(
              label: 'Seat reports',
              count: allReports
                  .where((report) => report.type == ReportType.seatAvailability)
                  .length,
              selected: _filter == _ReportFilter.seats,
              onTap: () => setState(() => _filter = _ReportFilter.seats),
            ),
            _FilterChip(
              label: 'Official GPS',
              count: allReports
                  .where((report) => report.source == ReportSource.official)
                  .length,
              selected: _filter == _ReportFilter.official,
              onTap: () => setState(() => _filter = _ReportFilter.official),
            ),
          ],
        ),
        Gap.md,
        Row(
          children: <Widget>[
            StatusPill(
              label:
                  '${reports.length} report${reports.length == 1 ? '' : 's'}',
              tone: PillTone.navy,
              icon: Icons.list_alt_rounded,
            ),
            const Spacer(),
            Text('Newest first', style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
        Gap.sm,
        if (reports.isEmpty)
          EmptyState(
            title: 'No reports in this view',
            message: _filter == _ReportFilter.official
                ? 'No simulated official GPS feed entries are available. '
                      'Community reports remain separate from official data.'
                : 'No community reports match this filter yet. Submit a '
                      'sighting or seat report to help other passengers.',
            icon: Icons.campaign_outlined,
            action: OutlinedButton.icon(
              onPressed: () => setState(() => _filter = _ReportFilter.all),
              icon: const Icon(Icons.filter_alt_off_rounded, size: 18),
              label: const Text('Show all reports'),
            ),
          )
        else
          ...reports.map(
            (report) => Padding(
              padding: const EdgeInsets.only(bottom: 9),
              child: ReportCard(report: report, now: now),
            ),
          ),
        Gap.lg,
        const SectionHeader(
          title: 'Report freshness',
          subtitle:
              'Community reports can be delayed or inaccurate. Reports older '
              'than the freshness window are marked stale and should not be '
              'relied on without confirmation.',
          icon: Icons.schedule_rounded,
        ),
        Gap.md,
        const InfoBanner(
          tone: BannerTone.demo,
          title: 'Demonstration content',
          message:
              'Official GPS is not connected in this build. The single '
              'official-source entry is simulated to demonstrate how source '
              'types are kept distinct.',
        ),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.count,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      selected: selected,
      onSelected: (_) => onTap(),
      label: Text('$label · $count'),
      labelStyle: TextStyle(
        color: selected ? AppColors.navy : AppColors.textMuted,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
      selectedColor: AppColors.blueSoft,
      backgroundColor: AppColors.surface,
      side: BorderSide(
        color: selected
            ? AppColors.blue.withValues(alpha: 0.35)
            : AppColors.border,
      ),
    );
  }
}
