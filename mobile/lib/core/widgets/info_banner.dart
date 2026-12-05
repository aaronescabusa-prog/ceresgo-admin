import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum BannerTone { info, warning, success, danger, demo }

class InfoBanner extends StatelessWidget {
  const InfoBanner({
    super.key,
    required this.message,
    this.title,
    this.icon = Icons.info_outline_rounded,
    this.tone = BannerTone.info,
    this.action,
  });

  final String? title;
  final String message;
  final IconData icon;
  final BannerTone tone;
  final Widget? action;

  Color get _background {
    switch (tone) {
      case BannerTone.warning:
        return AppColors.warningSoft;
      case BannerTone.success:
        return AppColors.successSoft;
      case BannerTone.danger:
        return AppColors.dangerSoft;
      case BannerTone.demo:
        return AppColors.amberSoft;
      case BannerTone.info:
        return AppColors.infoSoft;
    }
  }

  Color get _foreground {
    switch (tone) {
      case BannerTone.warning:
        return AppColors.warning;
      case BannerTone.success:
        return AppColors.success;
      case BannerTone.danger:
        return AppColors.danger;
      case BannerTone.demo:
        return const Color(0xFF7A5E00);
      case BannerTone.info:
        return AppColors.info;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: _foreground.withValues(alpha: 0.16)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, size: 19, color: _foreground),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (title != null) ...<Widget>[
                  Text(
                    title!,
                    style: TextStyle(
                      color: _foreground,
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 3),
                ],
                Text(
                  message,
                  style: TextStyle(
                    color: _foreground.withValues(alpha: 0.92),
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
                if (action != null) ...<Widget>[
                  const SizedBox(height: 8),
                  action!,
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
