import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/app_export.dart';
import '../../../theme/app_theme.dart';

class FontSizeControlsWidget extends StatelessWidget {
  final double currentFontSize;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;
  final bool isNightMode;

  const FontSizeControlsWidget({
    Key? key,
    required this.currentFontSize,
    required this.onDecrease,
    required this.onIncrease,
    required this.isNightMode,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 1.h),
      decoration: BoxDecoration(
        color: isNightMode
            ? AppTheme.darkTheme.colorScheme.surface.withValues(alpha: 0.95)
            : AppTheme.lightTheme.colorScheme.surface.withValues(alpha: 0.95),
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: isNightMode ? AppTheme.shadowDark : AppTheme.shadowLight,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildFontButton(
            context: context,
            icon: 'text_decrease',
            label: 'A-',
            onPressed: onDecrease,
            isEnabled: currentFontSize > 12,
          ),
          SizedBox(width: 4.w),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
            decoration: BoxDecoration(
              color: isNightMode
                  ? AppTheme.darkTheme.colorScheme.primaryContainer
                  : AppTheme.lightTheme.colorScheme.primaryContainer,
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '${currentFontSize.toInt()}',
              style: GoogleFonts.inter(
                fontSize: 12.sp,
                fontWeight: FontWeight.w600,
                color: isNightMode
                    ? AppTheme.darkTheme.colorScheme.onPrimaryContainer
                    : AppTheme.lightTheme.colorScheme.onPrimaryContainer,
              ),
            ),
          ),
          SizedBox(width: 4.w),
          _buildFontButton(
            context: context,
            icon: 'text_increase',
            label: 'A+',
            onPressed: onIncrease,
            isEnabled: currentFontSize < 24,
          ),
        ],
      ),
    );
  }

  Widget _buildFontButton({
    required BuildContext context,
    required String icon,
    required String label,
    required VoidCallback onPressed,
    required bool isEnabled,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: isEnabled ? onPressed : null,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 3.w, vertical: 1.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isEnabled
                  ? (isNightMode
                      ? AppTheme.darkTheme.colorScheme.outline
                      : AppTheme.lightTheme.colorScheme.outline)
                  : (isNightMode
                      ? AppTheme.textDisabledDark
                      : AppTheme.textDisabledLight),
              width: 1,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                  color: isEnabled
                      ? (isNightMode
                          ? AppTheme.textPrimaryDark
                          : AppTheme.textPrimaryLight)
                      : (isNightMode
                          ? AppTheme.textDisabledDark
                          : AppTheme.textDisabledLight),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}