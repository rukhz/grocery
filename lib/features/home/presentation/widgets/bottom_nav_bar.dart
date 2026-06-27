import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/constants/app_colors.dart';

import '../../../../core/widgets/icon_badge.dart';
import '../../../cart/providers/cart_provider.dart';

class BottomNavBar extends ConsumerWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const BottomNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cartCount = ref.watch(cartCountProvider);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.white,
        border: const Border(
          top: BorderSide(color: AppColors.border, width: 0.8),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 6.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _NavBarItem(
                icon: const Icon(Icons.home_outlined, size: 22, color: AppColors.textGrey),
                activeIcon: const Icon(Icons.home, size: 22, color: AppColors.primaryGreen),
                label: 'Home',
                isSelected: currentIndex == 0,
                onTap: () => onTap(0),
              ),
              _NavBarItem(
                icon: const IconBadge(
                  icon: Icon(Icons.favorite_border, size: 22, color: AppColors.textGrey),
                  count: 1,
                ),
                activeIcon: const IconBadge(
                  icon: Icon(Icons.favorite, size: 22, color: AppColors.primaryGreen),
                  count: 1,
                ),
                label: 'Favourites',
                isSelected: currentIndex == 1,
                onTap: () => onTap(1),
              ),
              _NavBarItem(
                icon: IconBadge(
                  icon: const Icon(Icons.shopping_cart_outlined, size: 22, color: AppColors.textGrey),
                  count: cartCount,
                ),
                activeIcon: IconBadge(
                  icon: const Icon(Icons.shopping_cart, size: 22, color: AppColors.primaryGreen),
                  count: cartCount,
                ),
                label: 'Cart',
                isSelected: currentIndex == 2,
                onTap: () => onTap(2),
              ),
              _NavBarItem(
                icon: const IconBadge(
                  icon: Icon(Icons.notifications_outlined, size: 22, color: AppColors.textGrey),
                  count: 1,
                ),
                activeIcon: const IconBadge(
                  icon: Icon(Icons.notifications, size: 22, color: AppColors.primaryGreen),
                  count: 1,
                ),
                label: 'Notification',
                isSelected: currentIndex == 3,
                onTap: () => onTap(3),
              ),
              _NavBarItem(
                icon: const Icon(Icons.person_outline, size: 22, color: AppColors.textGrey),
                activeIcon: const Icon(Icons.person, size: 22, color: AppColors.primaryGreen),
                label: 'Account',
                isSelected: currentIndex == 4,
                onTap: () => onTap(4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavBarItem extends StatelessWidget {
  final Widget icon;
  final Widget activeIcon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _NavBarItem({
    required this.icon,
    required this.activeIcon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          isSelected ? activeIcon : icon,
          const SizedBox(height: 3),
          Text(
            label,
            style: TextStyle(
              fontSize: 9,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
              color: isSelected ? AppColors.primaryGreen : AppColors.textGrey,
            ),
          ),
        ],
      ),
    );
  }
}
