import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

enum FavoritesSortType {
  recentlyAdded,
  alphabetical,
  category,
}

class FavoritesSortOptions extends StatelessWidget {
  final FavoritesSortType selectedSort;
  final ValueChanged<FavoritesSortType>? onSortChanged;

  const FavoritesSortOptions({
    Key? key,
    required this.selectedSort,
    this.onSortChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      child: Row(
        children: [
          Text(
            'Trier par:',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondaryLight,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(width: 3.w),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _buildSortChip(
                    label: 'Récemment ajoutés',
                    sortType: FavoritesSortType.recentlyAdded,
                    icon: 'schedule',
                  ),
                  SizedBox(width: 2.w),
                  _buildSortChip(
                    label: 'Alphabétique',
                    sortType: FavoritesSortType.alphabetical,
                    icon: 'sort_by_alpha',
                  ),
                  SizedBox(width: 2.w),
                  _buildSortChip(
                    label: 'Catégorie',
                    sortType: FavoritesSortType.category,
                    icon: 'category',
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSortChip({
    required String label,
    required FavoritesSortType sortType,
    required String icon,
  }) {
    final isSelected = selectedSort == sortType;

    return GestureDetector(
      onTap: () => onSortChanged?.call(sortType),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
        decoration: BoxDecoration(
          color: isSelected
              ? AppTheme.lightTheme.colorScheme.primary
              : AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? AppTheme.lightTheme.colorScheme.primary
                : AppTheme.borderLight,
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            CustomIconWidget(
              iconName: icon,
              color: isSelected
                  ? AppTheme.lightTheme.colorScheme.onPrimary
                  : AppTheme.textSecondaryLight,
              size: 16,
            ),
            SizedBox(width: 1.w),
            Text(
              label,
              style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                color: isSelected
                    ? AppTheme.lightTheme.colorScheme.onPrimary
                    : AppTheme.textSecondaryLight,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
