import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/app_export.dart';

class LyricsDisplayWidget extends StatefulWidget {
  final String lyrics;
  final double fontSize;
  final bool isNightMode;
  final VoidCallback? onDoubleTap;
  final Function(String)? onTextSelected;

  const LyricsDisplayWidget({
    Key? key,
    required this.lyrics,
    required this.fontSize,
    required this.isNightMode,
    this.onDoubleTap,
    this.onTextSelected,
  }) : super(key: key);

  @override
  State<LyricsDisplayWidget> createState() => _LyricsDisplayWidgetState();
}

class _LyricsDisplayWidgetState extends State<LyricsDisplayWidget> {
  final GlobalKey _lyricsKey = GlobalKey();

  void _showContextMenu(BuildContext context, String selectedText) {
    showModalBottomSheet(
      context: context,
      backgroundColor: widget.isNightMode
          ? AppTheme.darkTheme.colorScheme.surface
          : AppTheme.lightTheme.colorScheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) => Container(
        padding: EdgeInsets.all(4.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12.w,
              height: 0.5.h,
              decoration: BoxDecoration(
                color: widget.isNightMode
                    ? AppTheme.textSecondaryDark
                    : AppTheme.textSecondaryLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 3.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'copy',
                color: widget.isNightMode
                    ? AppTheme.textPrimaryDark
                    : AppTheme.textPrimaryLight,
                size: 24,
              ),
              title: Text(
                'Copier le texte',
                style: widget.isNightMode
                    ? AppTheme.darkTheme.textTheme.bodyLarge
                    : AppTheme.lightTheme.textTheme.bodyLarge,
              ),
              onTap: () {
                Clipboard.setData(ClipboardData(text: selectedText));
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Texte copié dans le presse-papiers'),
                    backgroundColor: widget.isNightMode
                        ? AppTheme.darkTheme.colorScheme.primary
                        : AppTheme.lightTheme.colorScheme.primary,
                  ),
                );
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'share',
                color: widget.isNightMode
                    ? AppTheme.textPrimaryDark
                    : AppTheme.textPrimaryLight,
                size: 24,
              ),
              title: Text(
                'Partager le texte',
                style: widget.isNightMode
                    ? AppTheme.darkTheme.textTheme.bodyLarge
                    : AppTheme.lightTheme.textTheme.bodyLarge,
              ),
              onTap: () {
                Navigator.pop(context);
                if (widget.onTextSelected != null) {
                  widget.onTextSelected!(selectedText);
                }
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onDoubleTap: widget.onDoubleTap,
      child: Container(
        width: double.infinity,
        padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
        child: SelectableText(
          widget.lyrics,
          key: _lyricsKey,
          style: GoogleFonts.crimsonText(
            fontSize: widget.fontSize.sp,
            fontWeight: FontWeight.w400,
            color: widget.isNightMode
                ? AppTheme.textPrimaryDark
                : AppTheme.textPrimaryLight,
            height: 1.6,
            letterSpacing: 0.3,
          ),
          textAlign: TextAlign.left,
          onSelectionChanged: (selection, cause) {
            if (selection.baseOffset != selection.extentOffset) {
              final selectedText = widget.lyrics.substring(
                selection.baseOffset,
                selection.extentOffset,
              );
              if (selectedText.trim().isNotEmpty) {
                Future.delayed(Duration(milliseconds: 100), () {
                  _showContextMenu(context, selectedText);
                });
              }
            }
          },
          contextMenuBuilder: (context, editableTextState) {
            return Container(); // Hide default context menu
          },
        ),
      ),
    );
  }
}