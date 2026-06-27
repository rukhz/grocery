import 'package:flutter/material.dart';
import 'package:flutter_svg/svg.dart';
import 'package:grocery_app/core/constants/icons.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_spacing.dart';

class HomeHeader extends StatelessWidget {
  final VoidCallback? onRetailTap;
  final VoidCallback? onWholesaleTap;
  final VoidCallback? onCombosTap;

  const HomeHeader({
    super.key,
    this.onRetailTap,
    this.onWholesaleTap,
    this.onCombosTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.l,
        vertical: AppSpacing.s,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Logo
          const LogoWidget(),

          // Navigation Badges
          Row(
            children: [
              _HeaderNavButton(
                icon: IconsApp.retail,
                label: 'Retail',
                height: 20,
                width: 20,
                color: Colors.deepPurple,
                onTap: onRetailTap,
              ),
              const SizedBox(width: AppSpacing.m),
              _HeaderNavButton(
                icon: IconsApp.wholesale,
                label: 'Wholesale',
                height: 15,
                width: 15,
                color: Colors.orange,
                onTap: onWholesaleTap,
              ),
              const SizedBox(width: AppSpacing.m),
              _HeaderNavButton(
                icon: IconsApp.combo,
                label: 'Combos',
                color: Colors.blue,
                onTap: onCombosTap,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class LogoWidget extends StatelessWidget {
  const LogoWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        const Icon(
          Icons.eco, // Sprout leaf icon at the top
          color: AppColors.primaryGreen,
          size: 18,
        ),
        Text(
          'm',
          style: TextStyle(
            color: AppColors.accentYellow,
            fontSize: 28,
            fontWeight: FontWeight.w900,
            height: 0.7,
            fontFamily: 'Outfit',
          ),
        ),
      ],
    );
  }
}

class _HeaderNavButton extends StatelessWidget {
  final String icon;
  final String label;
  final Color color;
  final double height;
  final double width;
  final VoidCallback? onTap;

  const _HeaderNavButton({
    required this.icon,
    required this.label,
    required this.color,
    this.height=10,
    this.width=10,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(100),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              shape: BoxShape.circle,
            ),
            child: SvgPicture.asset(icon,height:height,width:width),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: AppColors.textGrey,
              fontSize: 9,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
