import 'package:flutter/material.dart';

import '../../data/models/announcement.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'status_pill.dart';

class AnnouncementCard extends StatelessWidget {
  const AnnouncementCard({
    super.key,
    required this.announcement,
    this.onTap,
    this.compact = false,
  });

  final Announcement announcement;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: EdgeInsets.all(compact ? 14 : 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.amberSoft,
                      borderRadius: BorderRadius.circular(11),
                    ),
                    child: const Icon(
                      Icons.campaign_outlined,
                      size: 19,
                      color: Color(0xFF8A6A00),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          announcement.title,
                          maxLines: compact ? 1 : 2,
                          overflow: TextOverflow.ellipsis,
                          style:
                              Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          <String>[
                            if (announcement.publishedAt != null)
                              formatRelative(announcement.publishedAt!),
                            announcement.audience,
                          ].join(' · '),
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  if (onTap != null)
                    const Icon(
                      Icons.chevron_right_rounded,
                      size: 20,
                      color: AppColors.textMuted,
                    ),
                ],
              ),
              if (!compact) ...<Widget>[
                const SizedBox(height: 10),
                Text(
                  announcement.body,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.text,
                      ),
                ),
              ],
              if (announcement.expiresAt != null && !compact) ...<Widget>[
                const SizedBox(height: 9),
                StatusPill(
                  label: 'Expires ${formatDate(announcement.expiresAt!)}',
                  dense: true,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
