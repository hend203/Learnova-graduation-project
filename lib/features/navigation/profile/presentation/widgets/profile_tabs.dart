import 'package:flutter/material.dart';
import 'package:learnova/core/constants/app_colors.dart';

class ProfileTabs extends StatelessWidget {
  final int selectedIndex;
  final Function(int) onTabSelected;

  const ProfileTabs({
    super.key,
    required this.selectedIndex,
    required this.onTabSelected,
  });

  static const _tabs = ['Campaign', 'History', 'Purchased', 'Favorites'];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(_tabs.length, (index) {
            final isSelected = selectedIndex == index;
            return GestureDetector(
              onTap: () => onTabSelected(index),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 12,
                      horizontal: 8,
                    ),
                    child: Text(
                      _tabs[index],
                      style: TextStyle(
                        color: isSelected
                            ? AppColors.primaryStart
                            : AppColors.assets,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  if (isSelected)
                    Container(
                      height: 2,
                      width: 60,
                      color: AppColors.primaryStart,
                    ),
                ],
              ),
            );
          }),
        ),
      ],
    );
  }
}
