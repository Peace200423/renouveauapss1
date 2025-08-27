import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class BottomNavigationWidget extends StatelessWidget {
  final int currentIndex;
  final Function(int) onTap;

  const BottomNavigationWidget({
    Key? key,
    required this.currentIndex,
    required this.onTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        boxShadow: [
          BoxShadow(
            color: AppTheme.shadowLight,
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: BottomNavigationBar(
          currentIndex: currentIndex,
          onTap: onTap,
          type: BottomNavigationBarType.fixed,
          backgroundColor: AppTheme.lightTheme.colorScheme.surface,
          selectedItemColor: AppTheme.lightTheme.colorScheme.primary,
          unselectedItemColor: AppTheme.textSecondaryLight,
          elevation: 0,
          selectedLabelStyle:
              AppTheme.lightTheme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: AppTheme.lightTheme.textTheme.labelSmall,
          items: [
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 0.5.h),
                child: CustomIconWidget(
                  iconName: 'category',
                  color: currentIndex == 0
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.textSecondaryLight,
                  size: 6.w,
                ),
              ),
              label: 'Catégories',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 0.5.h),
                child: CustomIconWidget(
                  iconName: 'favorite',
                  color: currentIndex == 1
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.textSecondaryLight,
                  size: 6.w,
                ),
              ),
              label: 'Favoris',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 0.5.h),
                child: CustomIconWidget(
                  iconName: 'search',
                  color: currentIndex == 2
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.textSecondaryLight,
                  size: 6.w,
                ),
              ),
              label: 'Recherche',
            ),
            BottomNavigationBarItem(
              icon: Padding(
                padding: EdgeInsets.only(bottom: 0.5.h),
                child: CustomIconWidget(
                  iconName: 'settings',
                  color: currentIndex == 3
                      ? AppTheme.lightTheme.colorScheme.primary
                      : AppTheme.textSecondaryLight,
                  size: 6.w,
                ),
              ),
              label: 'Paramètres',
            ),
          ],
        ),
      ),
    );
  }
}
