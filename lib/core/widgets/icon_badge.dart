import 'package:flutter/material.dart';
import '../constants/app_colors.dart';

class IconBadge extends StatelessWidget {
  final Widget icon;
  final int count;
  final Color badgeColor;
  final Color textColor;

  const IconBadge({
    super.key,
    required this.icon,
    required this.count,
    this.badgeColor = AppColors.accentYellow,
    this.textColor = AppColors.textDark,
  });

  @override
  Widget build(BuildContext context) {
    if (count <= 0) {
      return icon;
    }

    return Stack(
      clipBehavior: Clip.none,
      children: [
        icon,
        Positioned(
          right: -4,
          top: -4,
          child: Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: badgeColor,
              shape: BoxShape.circle,
            ),
            constraints: const BoxConstraints(
              minWidth: 14,
              minHeight: 14,
            ),
            child: Center(
              child: Text(
                '$count',
                style: TextStyle(
                  color: textColor,
                  fontSize: 8,
                  fontWeight: FontWeight.bold,
                  height: 1.0,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ),
      ],
    );
  }
}
