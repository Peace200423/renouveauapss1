import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SortHeaderWidget extends StatelessWidget {
  final bool isAlphabetical;
  final VoidCallback onSortToggle;
  final int songCount;
  final String categoryName;

  const SortHeaderWidget({
    Key? key,
    required this.isAlphabetical,
    required this.onSortToggle,
    required this.songCount,
    required this.categoryName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
      decoration: BoxDecoration(
        color: AppTheme.secondaryLight.withValues(alpha: 0.3),
        border: Border(
          bottom: BorderSide(
            color: AppTheme.borderLight,
            width: 1,
          ),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  categoryName,
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: AppTheme.textPrimaryLight,
                  ),
                ),
                SizedBox(height: 0.5.h),
                Text(
                  '$songCount chant${songCount > 1 ? 's' : ''}',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
          GestureDetector(
            onTap: onSortToggle,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: isAlphabetical
                    ? AppTheme.primaryLight.withValues(alpha: 0.1)
                    : Colors.transparent,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: isAlphabetical
                      ? AppTheme.primaryLight
                      : AppTheme.borderLight,
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CustomIconWidget(
                    iconName: isAlphabetical ? 'sort_by_alpha' : 'sort',
                    color: isAlphabetical
                        ? AppTheme.primaryLight
                        : AppTheme.textSecondaryLight,
                    size: 4.w,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    isAlphabetical ? 'A-Z' : 'Défaut',
                    style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                      color: isAlphabetical
                          ? AppTheme.primaryLight
                          : AppTheme.textSecondaryLight,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
