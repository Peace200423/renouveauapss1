import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class SearchResultCardWidget extends StatelessWidget {
  final Map<String, dynamic> song;
  final String searchTerm;
  final VoidCallback onTap;
  final VoidCallback onFavoriteToggle;

  const SearchResultCardWidget({
    Key? key,
    required this.song,
    required this.searchTerm,
    required this.onTap,
    required this.onFavoriteToggle,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final String title = song['title'] as String? ?? '';
    final String category = song['category'] as String? ?? '';
    final String lyrics = song['lyrics'] as String? ?? '';
    final bool isFavorite = song['isFavorite'] as bool? ?? false;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
        padding: EdgeInsets.all(4.w),
        decoration: BoxDecoration(
          color: AppTheme.lightTheme.colorScheme.surface,
          borderRadius: BorderRadius.circular(12.0),
          border: Border.all(
            color:
                AppTheme.lightTheme.colorScheme.outline.withValues(alpha: 0.3),
            width: 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      RichText(
                        text: _highlightSearchTerm(
                          title,
                          searchTerm,
                          AppTheme.lightTheme.textTheme.titleMedium!,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      SizedBox(height: 0.5.h),
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 2.w,
                          vertical: 0.5.h,
                        ),
                        decoration: BoxDecoration(
                          color: AppTheme.lightTheme.colorScheme.primary
                              .withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        child: Text(
                          category,
                          style: AppTheme.lightTheme.textTheme.labelSmall
                              ?.copyWith(
                            color: AppTheme.lightTheme.colorScheme.primary,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                GestureDetector(
                  onTap: onFavoriteToggle,
                  child: Container(
                    padding: EdgeInsets.all(2.w),
                    child: CustomIconWidget(
                      iconName: isFavorite ? 'favorite' : 'favorite_border',
                      color: isFavorite
                          ? AppTheme.lightTheme.colorScheme.primary
                          : AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                      size: 6.w,
                    ),
                  ),
                ),
              ],
            ),
            if (lyrics.isNotEmpty) ...[
              SizedBox(height: 1.h),
              RichText(
                text: _highlightSearchTerm(
                  _getSnippet(lyrics, searchTerm),
                  searchTerm,
                  AppTheme.lightTheme.textTheme.bodySmall!.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurfaceVariant,
                  ),
                ),
                maxLines: 3,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ],
        ),
      ),
    );
  }

  TextSpan _highlightSearchTerm(
      String text, String searchTerm, TextStyle baseStyle) {
    if (searchTerm.isEmpty) {
      return TextSpan(text: text, style: baseStyle);
    }

    final List<TextSpan> spans = [];
    final String lowerText = text.toLowerCase();
    final String lowerSearchTerm = searchTerm.toLowerCase();

    int start = 0;
    int index = lowerText.indexOf(lowerSearchTerm);

    while (index != -1) {
      if (index > start) {
        spans.add(TextSpan(
          text: text.substring(start, index),
          style: baseStyle,
        ));
      }

      spans.add(TextSpan(
        text: text.substring(index, index + searchTerm.length),
        style: baseStyle.copyWith(
          fontWeight: FontWeight.bold,
          backgroundColor:
              AppTheme.lightTheme.colorScheme.primary.withValues(alpha: 0.2),
        ),
      ));

      start = index + searchTerm.length;
      index = lowerText.indexOf(lowerSearchTerm, start);
    }

    if (start < text.length) {
      spans.add(TextSpan(
        text: text.substring(start),
        style: baseStyle,
      ));
    }

    return TextSpan(children: spans);
  }

  String _getSnippet(String lyrics, String searchTerm) {
    if (searchTerm.isEmpty) {
      return lyrics.length > 150 ? '${lyrics.substring(0, 150)}...' : lyrics;
    }

    final String lowerLyrics = lyrics.toLowerCase();
    final String lowerSearchTerm = searchTerm.toLowerCase();
    final int index = lowerLyrics.indexOf(lowerSearchTerm);

    if (index == -1) {
      return lyrics.length > 150 ? '${lyrics.substring(0, 150)}...' : lyrics;
    }

    const int snippetLength = 150;
    final int start = (index - 50).clamp(0, lyrics.length);
    final int end = (start + snippetLength).clamp(0, lyrics.length);

    String snippet = lyrics.substring(start, end);
    if (start > 0) snippet = '...$snippet';
    if (end < lyrics.length) snippet = '$snippet...';

    return snippet;
  }
}
