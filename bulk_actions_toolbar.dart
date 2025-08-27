import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../../core/app_export.dart';

class BulkActionsToolbar extends StatelessWidget {
  final int selectedCount;
  final VoidCallback? onRemoveSelected;
  final VoidCallback? onShareAll;
  final VoidCallback? onSelectAll;
  final VoidCallback? onDeselectAll;
  final bool isAllSelected;

  const BulkActionsToolbar({
    Key? key,
    required this.selectedCount,
    this.onRemoveSelected,
    this.onShareAll,
    this.onSelectAll,
    this.onDeselectAll,
    this.isAllSelected = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 4.w, vertical: 2.h),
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
        child: Row(
          children: [
            Text(
              '$selectedCount sélectionné${selectedCount > 1 ? 's' : ''}',
              style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                color: AppTheme.textPrimaryLight,
                fontWeight: FontWeight.w600,
              ),
            ),
            const Spacer(),
            TextButton.icon(
              onPressed: isAllSelected ? onDeselectAll : onSelectAll,
              icon: CustomIconWidget(
                iconName: isAllSelected ? 'deselect' : 'select_all',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 20,
              ),
              label: Text(
                isAllSelected ? 'Tout désélectionner' : 'Tout sélectionner',
                style: AppTheme.lightTheme.textTheme.labelMedium?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            SizedBox(width: 2.w),
            IconButton(
              onPressed: selectedCount > 0 ? onShareAll : null,
              icon: CustomIconWidget(
                iconName: 'share',
                color: selectedCount > 0
                    ? AppTheme.lightTheme.colorScheme.primary
                    : AppTheme.textDisabledLight,
                size: 24,
              ),
              tooltip: 'Partager la sélection',
            ),
            IconButton(
              onPressed: selectedCount > 0 ? onRemoveSelected : null,
              icon: CustomIconWidget(
                iconName: 'delete',
                color:
                    selectedCount > 0 ? Colors.red : AppTheme.textDisabledLight,
                size: 24,
              ),
              tooltip: 'Supprimer la sélection',
            ),
          ],
        ),
      ),
    );
  }
}
