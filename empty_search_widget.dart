import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class EmptySearchWidget extends StatelessWidget {
  final String searchTerm;
  final List<String> suggestions;
  final Function(String) onSuggestionTap;

  const EmptySearchWidget({
    Key? key,
    required this.searchTerm,
    required this.suggestions,
    required this.onSuggestionTap,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(8.w),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CustomImageWidget(
            imageUrl:
                "https://images.pexels.com/photos/8468/guitar-music-vintage-classic.jpg?auto=compress&cs=tinysrgb&w=1260&h=750&dpr=1",
            width: 40.w,
            height: 30.h,
            fit: BoxFit.cover,
          ),
          SizedBox(height: 4.h),
          Text(
            searchTerm.isEmpty
                ? 'Recherchez vos chants favoris'
                : 'Aucun résultat trouvé',
            style: AppTheme.lightTheme.textTheme.headlineSmall?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 2.h),
          Text(
            searchTerm.isEmpty
                ? 'Utilisez la barre de recherche pour trouver des chants par titre, paroles ou catégorie'
                : 'Aucun chant ne correspond à "${searchTerm}". Essayez avec d\'autres mots-clés.',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
          if (suggestions.isNotEmpty) ...[
            SizedBox(height: 4.h),
            Text(
              'Suggestions:',
              style: AppTheme.lightTheme.textTheme.titleSmall?.copyWith(
                color: AppTheme.lightTheme.colorScheme.onSurface,
              ),
            ),
            SizedBox(height: 2.h),
            Wrap(
              spacing: 2.w,
              runSpacing: 1.h,
              alignment: WrapAlignment.center,
              children: suggestions.map((suggestion) {
                return GestureDetector(
                  onTap: () => onSuggestionTap(suggestion),
                  child: Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 4.w,
                      vertical: 1.5.h,
                    ),
                    decoration: BoxDecoration(
                      color: AppTheme.lightTheme.colorScheme.primary
                          .withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20.0),
                      border: Border.all(
                        color: AppTheme.lightTheme.colorScheme.primary
                            .withValues(alpha: 0.3),
                        width: 1.0,
                      ),
                    ),
                    child: Text(
                      suggestion,
                      style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                        color: AppTheme.lightTheme.colorScheme.primary,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
