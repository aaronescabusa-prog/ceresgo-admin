import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

enum PillTone {
  neutral,
  info,
  success,
  warning,
  danger,
  navy,
  gold,
}

class StatusPill extends StatelessWidget {
  const StatusPill({
    super.key,
    required this.label,
    this.tone = PillTone.neutral,
    this.icon,
    this.dense = false,
  });

  final String label;
  final PillTone tone;
  final IconData? icon;
  final bool dense;

  Color get _background {
    switch (tone) {
      case PillTone.info:
        return AppColors.infoSoft;
      case PillTone.success:
        return AppColors.successSoft;
      case PillTone.warning:
        return AppColors.warningSoft;
      case PillTone.danger:
        return AppColors.dangerSoft;
      case PillTone.navy:
        return AppColors.blueSoft;
      case PillTone.gold:
        return AppColors.amberSoft;
      case PillTone.neutral:
        return AppColors.surfaceMuted;
    }
  }

  Color get _foreground {
    switch (tone) {
      case PillTone.info:
        return AppColors.info;
      case PillTone.success:
        return AppColors.success;
      case PillTone.warning:
        return AppColors.warning;
      case PillTone.danger:
        return AppColors.danger;
      case PillTone.navy:
        return AppColors.navy;
      case PillTone.gold:
        return const Color(0xFF8A6A00);
      case PillTone.neutral:
        return AppColors.textMuted;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 10,
        vertical: dense ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: _background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: dense ? 11 : 13, color: _foreground),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              color: _foreground,
              fontSize: dense ? 10.5 : 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
