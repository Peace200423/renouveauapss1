import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/app_export.dart';

class NightModeToggleWidget extends StatelessWidget {
  final bool isNightMode;
  final ValueChanged<bool> onToggle;

  const NightModeToggleWidget({
    Key? key,
    required this.isNightMode,
    required this.onToggle,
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
          CustomIconWidget(
            iconName: isNightMode ? 'light_mode' : 'dark_mode',
            color: isNightMode
                ? AppTheme.textSecondaryDark
                : AppTheme.textSecondaryLight,
            size: 20,
          ),
          SizedBox(width: 2.w),
          Switch(
            value: isNightMode,
            onChanged: onToggle,
            activeColor: isNightMode
                ? AppTheme.darkTheme.colorScheme.primary
                : AppTheme.lightTheme.colorScheme.primary,
            inactiveThumbColor: isNightMode
                ? AppTheme.textDisabledDark
                : AppTheme.textDisabledLight,
            inactiveTrackColor:
                isNightMode ? AppTheme.borderDark : AppTheme.borderLight,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
          ),
          SizedBox(width: 2.w),
          Text(
            isNightMode ? 'Nuit' : 'Jour',
            style: GoogleFonts.inter(
              fontSize: 12.sp,
              fontWeight: FontWeight.w500,
              color: isNightMode
                  ? AppTheme.textPrimaryDark
                  : AppTheme.textPrimaryLight,
            ),
          ),
        ],
      ),
    );
  }
}