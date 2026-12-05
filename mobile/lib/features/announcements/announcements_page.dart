import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/widgets/announcement_card.dart';
import '../../core/widgets/content_width.dart';
import '../../core/widgets/empty_state.dart';
import '../../core/widgets/info_banner.dart';
import '../../data/models/announcement.dart';
import '../../state/app_scope.dart';

class AnnouncementsPage extends StatelessWidget {
  const AnnouncementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final state = AppScope.of(context);
    final announcements = state.announcements;

    return Scaffold(
      appBar: AppBar(title: const Text('Announcements')),
      body: PageBody(
        onRefresh: state.refresh,
        children: <Widget>[
          const InfoBanner(
            tone: BannerTone.info,
            title: 'Published service notices',
            message:
                'Announcements are published by administrators. Only currently '
                'visible notices are shown.',
            icon: Icons.campaign_outlined,
          ),
          Gap.md,
          if (announcements.isEmpty)
            const EmptyState(
              title: 'No announcements',
              message:
                  'There are no published announcements that are currently '
                  'visible.',
              icon: Icons.campaign_outlined,
            )
          else
            ...announcements.map(
              (announcement) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AnnouncementCard(
                  announcement: announcement,
                  onTap: () => showAnnouncementSheet(context, announcement),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

Future<void> showAnnouncementSheet(
  BuildContext context,
  Announcement announcement,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      color: AppColors.amberSoft,
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.campaign_outlined,
                      color: Color(0xFF8A6A00),
                    ),
                  ),
                  const SizedBox(width: 11),
                  Expanded(
                    child: Text(
                      announcement.title,
                      style: Theme.of(sheetContext).textTheme.titleLarge
                          ?.copyWith(
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 7,
                runSpacing: 7,
                children: <Widget>[
                  _MetaPill(label: announcement.audience),
                  if (announcement.publishedAt != null)
                    _MetaPill(
                      label:
                          'Published ${formatDate(announcement.publishedAt!)}',
                    ),
                  if (announcement.expiresAt != null)
                    _MetaPill(
                      label: 'Expires ${formatDate(announcement.expiresAt!)}',
                    ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                announcement.body,
                style: Theme.of(sheetContext).textTheme.bodyMedium?.copyWith(
                      height: 1.55,
                    ),
              ),
              const SizedBox(height: 18),
              const InfoBanner(
                tone: BannerTone.demo,
                message:
                    'Demonstration announcement. Validate service details with '
                    'an authorized source before travel.',
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
            ),
      ),
    );
  }
}
