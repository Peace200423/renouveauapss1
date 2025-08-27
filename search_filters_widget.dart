import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SearchFiltersWidget extends StatelessWidget {
  final List<String> categories;
  final String? selectedCategory;
  final bool favoritesOnly;
  final bool exactMatch;
  final Function(String?) onCategoryChanged;
  final Function(bool) onFavoritesOnlyChanged;
  final Function(bool) onExactMatchChanged;

  const SearchFiltersWidget({
    Key? key,
    required this.categories,
    this.selectedCategory,
    required this.favoritesOnly,
    required this.exactMatch,
    required this.onCategoryChanged,
    required this.onFavoritesOnlyChanged,
    required this.onExactMatchChanged,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(4.w),
      decoration: BoxDecoration(
        color: AppTheme.lightTheme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(
          top: Radius.circular(20.0),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Filtres de recherche',
                style: AppTheme.lightTheme.textTheme.titleMedium,
              ),
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: CustomIconWidget(
                  iconName: 'close',
                  color: AppTheme.lightTheme.colorScheme.onSurface,
                  size: 6.w,
                ),
              ),
            ],
          ),
          SizedBox(height: 3.h),
          Text(
            'Catégorie',
            style: AppTheme.lightTheme.textTheme.titleSmall,
          ),
          SizedBox(height: 1.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 3.w),
            decoration: BoxDecoration(
              border: Border.all(
                color: AppTheme.lightTheme.colorScheme.outline,
              ),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                value: selectedCategory,
                hint: Text(
                  'Toutes les catégories',
                  style: AppTheme.lightTheme.textTheme.bodyMedium,
                ),
                items: [
                  DropdownMenuItem<String?>(
                    value: null,
                    child: Text(
                      'Toutes les catégories',
                      style: AppTheme.lightTheme.textTheme.bodyMedium,
                    ),
                  ),
                  ...categories.map((category) {
                    return DropdownMenuItem<String?>(
                      value: category,
                      child: Text(
                        category,
                        style: AppTheme.lightTheme.textTheme.bodyMedium,
                      ),
                    );
                  }).toList(),
                ],
                onChanged: onCategoryChanged,
              ),
            ),
          ),
          SizedBox(height: 2.h),
          Row(
            children: [
              Checkbox(
                value: favoritesOnly,
                onChanged: (value) => onFavoritesOnlyChanged(value ?? false),
              ),
              Expanded(
                child: Text(
                  'Favoris uniquement',
                  style: AppTheme.lightTheme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          Row(
            children: [
              Checkbox(
                value: exactMatch,
                onChanged: (value) => onExactMatchChanged(value ?? false),
              ),
              Expanded(
                child: Text(
                  'Correspondance exacte',
                  style: AppTheme.lightTheme.textTheme.bodyMedium,
                ),
              ),
            ],
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }
}
