import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../core/app_export.dart';

class FavoriteFabWidget extends StatefulWidget {
  final bool isFavorite;
  final VoidCallback onToggle;
  final bool isNightMode;

  const FavoriteFabWidget({
    Key? key,
    required this.isFavorite,
    required this.onToggle,
    required this.isNightMode,
  }) : super(key: key);

  @override
  State<FavoriteFabWidget> createState() => _FavoriteFabWidgetState();
}

class _FavoriteFabWidgetState extends State<FavoriteFabWidget>
    with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: Duration(milliseconds: 200),
      vsync: this,
    );
    _scaleAnimation = Tween<double>(
      begin: 1.0,
      end: 1.2,
    ).animate(CurvedAnimation(
      parent: _animationController,
      curve: Curves.elasticOut,
    ));
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleTap() {
    // Haptic feedback
    HapticFeedback.lightImpact();

    // Animate the button
    _animationController.forward().then((_) {
      _animationController.reverse();
    });

    // Call the toggle function
    widget.onToggle();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _scaleAnimation,
      builder: (context, child) {
        return Transform.scale(
          scale: _scaleAnimation.value,
          child: FloatingActionButton(
            onPressed: _handleTap,
            backgroundColor: widget.isFavorite
                ? (widget.isNightMode
                    ? AppTheme.darkTheme.colorScheme.primary
                    : AppTheme.lightTheme.colorScheme.primary)
                : (widget.isNightMode
                    ? AppTheme.darkTheme.colorScheme.surface
                    : AppTheme.lightTheme.colorScheme.surface),
            foregroundColor: widget.isFavorite
                ? (widget.isNightMode
                    ? AppTheme.darkTheme.colorScheme.onPrimary
                    : AppTheme.lightTheme.colorScheme.onPrimary)
                : (widget.isNightMode
                    ? AppTheme.textSecondaryDark
                    : AppTheme.textSecondaryLight),
            elevation: widget.isNightMode ? 6 : 4,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
              side: widget.isFavorite
                  ? BorderSide.none
                  : BorderSide(
                      color: widget.isNightMode
                          ? AppTheme.borderDark
                          : AppTheme.borderLight,
                      width: 1,
                    ),
            ),
            child: AnimatedSwitcher(
              duration: Duration(milliseconds: 300),
              transitionBuilder: (child, animation) {
                return ScaleTransition(
                  scale: animation,
                  child: child,
                );
              },
              child: CustomIconWidget(
                key: ValueKey(widget.isFavorite),
                iconName: widget.isFavorite ? 'favorite' : 'favorite_border',
                color: widget.isFavorite
                    ? (widget.isNightMode
                        ? AppTheme.darkTheme.colorScheme.onPrimary
                        : AppTheme.lightTheme.colorScheme.onPrimary)
                    : (widget.isNightMode
                        ? AppTheme.textSecondaryDark
                        : AppTheme.textSecondaryLight),
                size: 24,
              ),
            ),
          ),
        );
      },
    );
  }
}
