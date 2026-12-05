import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/app_dropdown.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/info_banner.dart';
import '../../data/models/bus_report.dart';
import '../../state/app_scope.dart';
import '../auth/auth_prompt.dart';

class SubmitReportPage extends StatefulWidget {
  const SubmitReportPage({super.key});

  @override
  State<SubmitReportPage> createState() => _SubmitReportPageState();
}

class _SubmitReportPageState extends State<SubmitReportPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _busController = TextEditingController();
  final TextEditingController _locationController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();

  ReportType _type = ReportType.sighting;
  int? _routeId;
  String? _seatAvailability;
  bool _submitting = false;

  @override
  void dispose() {
    _busController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final state = AppScope.read(context);
    if (!state.isSignedIn) {
      final signedIn = await promptSignIn(
        context,
        message: 'Sign in before submitting a community report.',
      );
      if (!signedIn || !mounted) {
        return;
      }
      await _submit();
      return;
    }
    if (_type == ReportType.seatAvailability && _seatAvailability == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select the current seat availability.')),
      );
      return;
    }
    setState(() => _submitting = true);
    try {
      await state.submitReport(
        type: _type,
        routeId: _routeId,
        busNumber: _busController.text,
        location: _locationController.text,
        seatAvailability: _seatAvailability,
        notes: _notesController.text,
      );
      if (!mounted) {
        return;
      }
      final stillQueued = state.queuedReportCount > 0;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            stillQueued
                ? 'Report saved on this device. It will sync when a writable '
                      'API connection is available.'
                : 'Community report submitted for moderation.',
          ),
        ),
      );
      Navigator.of(context).pop();
    } finally {
      if (mounted) {
        setState(() => _submitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final now = DateTime.now();

    return Scaffold(
      appBar: AppBar(title: const Text('Submit a report')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
          child: ContentWidth(
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: <Widget>[
                  const InfoBanner(
                    tone: BannerTone.info,
                    title: 'Community-submitted',
                    message:
                        'Your report is labelled as a community observation, '
                        'not official GPS data. Moderators may hide or expire '
                        'stale or abusive reports.',
                    icon: Icons.campaign_outlined,
                  ),
                  Gap.md,
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: <Widget>[
                          Text(
                            'Report type',
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          const SizedBox(height: 8),
                          SegmentedButton<ReportType>(
                            segments: const <ButtonSegment<ReportType>>[
                              ButtonSegment<ReportType>(
                                value: ReportType.sighting,
                                label: Text('Bus sighting'),
                                icon: Icon(Icons.directions_bus_outlined),
                              ),
                              ButtonSegment<ReportType>(
                                value: ReportType.seatAvailability,
                                label: Text('Seat report'),
                                icon: Icon(Icons.event_seat_outlined),
                              ),
                            ],
                            selected: <ReportType>{_type},
                            onSelectionChanged: (selection) => setState(() {
                              _type = selection.first;
                              if (_type != ReportType.seatAvailability) {
                                _seatAvailability = null;
                              }
                            }),
                          ),
                          const SizedBox(height: 14),
                          AppDropdown<int>(
                            label: 'Route (optional)',
                            icon: Icons.route_outlined,
                            value: _routeId ?? 0,
                            items: <DropdownMenuItem<int>>[
                              const DropdownMenuItem<int>(
                                value: 0,
                                child: Text('Not sure / not listed'),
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
                            onChanged: (value) => setState(
                              () => _routeId = value == 0 ? null : value,
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _busController,
                            textCapitalization: TextCapitalization.characters,
                            decoration: const InputDecoration(
                              labelText: 'Bus number or plate (optional)',
                              hintText: 'e.g. BUS-024',
                              prefixIcon: Icon(
                                Icons.directions_bus_outlined,
                                size: 20,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _locationController,
                            textCapitalization: TextCapitalization.words,
                            validator: (value) {
                              if (value == null || value.trim().length < 3) {
                                return 'Enter a landmark or location description.';
                              }
                              return null;
                            },
                            decoration: const InputDecoration(
                              labelText: 'Location or landmark',
                              hintText: 'e.g. Tagbilaran City terminal',
                              prefixIcon: Icon(Icons.place_outlined, size: 20),
                            ),
                          ),
                          if (_type == ReportType.seatAvailability) ...<Widget>[
                            const SizedBox(height: 14),
                            Text(
                              'Seat availability',
                              style: Theme.of(context).textTheme.labelLarge,
                            ),
                            const SizedBox(height: 7),
                            Wrap(
                              spacing: 7,
                              runSpacing: 7,
                              children: <Widget>[
                                _SeatChoice(
                                  label: 'Seats available',
                                  selected: _seatAvailability == 'available',
                                  onTap: () => setState(
                                    () => _seatAvailability = 'available',
                                  ),
                                ),
                                _SeatChoice(
                                  label: 'Limited seats',
                                  selected: _seatAvailability == 'limited',
                                  onTap: () => setState(
                                    () => _seatAvailability = 'limited',
                                  ),
                                ),
                                _SeatChoice(
                                  label: 'Full',
                                  selected: _seatAvailability == 'full',
                                  onTap: () => setState(
                                    () => _seatAvailability = 'full',
                                  ),
                                ),
                              ],
                            ),
                          ],
                          const SizedBox(height: 12),
                          TextFormField(
                            controller: _notesController,
                            maxLines: 3,
                            maxLength: 240,
                            textCapitalization: TextCapitalization.sentences,
                            decoration: const InputDecoration(
                              labelText: 'Notes (optional)',
                              hintText:
                                  'Direction, bus appearance, or other helpful '
                                  'details',
                              alignLabelWithHint: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Gap.md,
                  InfoBanner(
                    tone: BannerTone.demo,
                    title: 'Timestamp',
                    message:
                        'Recorded at ${formatDateTime(now)}. The server keeps '
                        'the client-recorded time and server-received time '
                        'separately so delayed uploads remain clear.',
                    icon: Icons.schedule_rounded,
                  ),
                  Gap.md,
                  if (!state.isSignedIn) ...<Widget>[
                    InfoBanner(
                      tone: BannerTone.warning,
                      message:
                          'Sign in to submit. Guest browsing stays read-only.',
                      action: TextButton(
                        onPressed: () => promptSignIn(
                          context,
                          message:
                              'Sign in to submit a community report from this '
                              'device.',
                        ),
                        child: const Text('Sign in'),
                      ),
                    ),
                    Gap.sm,
                  ],
                  FilledButton.icon(
                    onPressed: _submitting || !state.isSignedIn
                        ? null
                        : _submit,
                    icon: _submitting
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.send_rounded, size: 19),
                    label: Text(
                      _submitting ? 'Submitting…' : 'Submit community report',
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Reports are rate-limited and moderated. Do not include '
                    'personal information about other passengers.',
                    textAlign: TextAlign.center,
                    style: Theme.of(
                      context,
                    ).textTheme.bodySmall?.copyWith(fontSize: 11),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SeatChoice extends StatelessWidget {
  const _SeatChoice({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => onTap(),
      selectedColor: AppColors.blueSoft,
      labelStyle: TextStyle(
        color: selected ? AppColors.navy : AppColors.textMuted,
        fontWeight: FontWeight.w600,
        fontSize: 12,
      ),
    );
  }
}
