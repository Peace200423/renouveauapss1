import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/bottom_navigation_widget.dart';
import './widgets/category_header_widget.dart';
import './widgets/category_list_widget.dart';

class CategoryBrowseScreen extends StatefulWidget {
  const CategoryBrowseScreen({Key? key}) : super(key: key);

  @override
  State<CategoryBrowseScreen> createState() => _CategoryBrowseScreenState();
}

class _CategoryBrowseScreenState extends State<CategoryBrowseScreen> {
  int _currentBottomNavIndex = 0;
  bool _isLoading = true;
  List<Map<String, dynamic>> _categories = [];

  // Mock data for Catholic Charismatic Renewal song categories
  final List<Map<String, dynamic>> _mockCategories = [
    {
      "id": 1,
      "name": "Louange et Adoration",
      "songCount": 45,
      "iconName": "favorite",
      "description": "Chants de louange et d'adoration au Seigneur"
    },
    {
      "id": 2,
      "name": "Esprit Saint",
      "songCount": 32,
      "iconName": "air",
      "description": "Chants dédiés à l'Esprit Saint et ses dons"
    },
    {
      "id": 3,
      "name": "Eucharistie",
      "songCount": 28,
      "iconName": "local_dining",
      "description": "Chants pour la célébration eucharistique"
    },
    {
      "id": 4,
      "name": "Marie",
      "songCount": 24,
      "iconName": "star",
      "description": "Chants mariaux et dévotion à la Vierge Marie"
    },
    {
      "id": 5,
      "name": "Prière et Méditation",
      "songCount": 38,
      "iconName": "self_improvement",
      "description": "Chants contemplatifs et de méditation"
    },
    {
      "id": 6,
      "name": "Guérison et Délivrance",
      "songCount": 22,
      "iconName": "healing",
      "description": "Chants de guérison spirituelle et physique"
    },
    {
      "id": 7,
      "name": "Évangélisation",
      "songCount": 19,
      "iconName": "campaign",
      "description": "Chants missionnaires et d'évangélisation"
    },
    {
      "id": 8,
      "name": "Jeunesse",
      "songCount": 35,
      "iconName": "groups",
      "description": "Chants pour les jeunes et groupes de jeunes"
    },
    {
      "id": 9,
      "name": "Temps Liturgiques",
      "songCount": 41,
      "iconName": "calendar_today",
      "description": "Chants selon les temps de l'année liturgique"
    },
    {
      "id": 10,
      "name": "Réconciliation",
      "songCount": 16,
      "iconName": "handshake",
      "description": "Chants de pardon et réconciliation"
    },
    {
      "id": 11,
      "name": "Action de Grâces",
      "songCount": 29,
      "iconName": "celebration",
      "description": "Chants de remerciement et gratitude"
    },
    {
      "id": 12,
      "name": "Communion Fraternelle",
      "songCount": 21,
      "iconName": "people",
      "description": "Chants de communion et fraternité chrétienne"
    }
  ];

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }

  Future<void> _loadCategories() async {
    setState(() {
      _isLoading = true;
    });

    // Simulate database loading
    await Future.delayed(const Duration(seconds: 2));

    setState(() {
      _categories = List.from(_mockCategories);
      _isLoading = false;
    });
  }

  void _handleCategoryTap(Map<String, dynamic> category) {
    HapticFeedback.lightImpact();

    // Navigate to song list screen with category data
    Navigator.pushNamed(
      context,
      '/song-list-screen',
      arguments: {
        'categoryId': category['id'],
        'categoryName': category['name'],
        'songCount': category['songCount'],
      },
    );
  }

  void _handleCategoryLongPress(Map<String, dynamic> category) {
    HapticFeedback.mediumImpact();

    _showCategoryContextMenu(category);
  }

  void _showCategoryContextMenu(Map<String, dynamic> category) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppTheme.lightTheme.colorScheme.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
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
                color: AppTheme.borderLight,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            SizedBox(height: 3.h),
            Row(
              children: [
                Container(
                  width: 12.w,
                  height: 12.w,
                  decoration: BoxDecoration(
                    color: AppTheme.lightTheme.colorScheme.primary
                        .withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Center(
                    child: CustomIconWidget(
                      iconName: category['iconName'] as String? ?? 'music_note',
                      color: AppTheme.lightTheme.colorScheme.primary,
                      size: 6.w,
                    ),
                  ),
                ),
                SizedBox(width: 4.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category['name'] as String? ?? 'Catégorie',
                        style:
                            AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        category['description'] as String? ?? '',
                        style:
                            AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                          color: AppTheme.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: 3.h),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'playlist_play',
                color: AppTheme.lightTheme.colorScheme.primary,
                size: 6.w,
              ),
              title: Text(
                'Voir tous les chants',
                style: AppTheme.lightTheme.textTheme.bodyMedium,
              ),
              onTap: () {
                Navigator.pop(context);
                _handleCategoryTap(category);
              },
            ),
            ListTile(
              leading: CustomIconWidget(
                iconName: 'info_outline',
                color: AppTheme.textSecondaryLight,
                size: 6.w,
              ),
              title: Text(
                'Informations sur la catégorie',
                style: AppTheme.lightTheme.textTheme.bodyMedium,
              ),
              onTap: () {
                Navigator.pop(context);
                _showCategoryInfo(category);
              },
            ),
            SizedBox(height: 2.h),
          ],
        ),
      ),
    );
  }

  void _showCategoryInfo(Map<String, dynamic> category) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppTheme.lightTheme.colorScheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        title: Row(
          children: [
            CustomIconWidget(
              iconName: category['iconName'] as String? ?? 'music_note',
              color: AppTheme.lightTheme.colorScheme.primary,
              size: 6.w,
            ),
            SizedBox(width: 3.w),
            Expanded(
              child: Text(
                category['name'] as String? ?? 'Catégorie',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              category['description'] as String? ?? '',
              style: AppTheme.lightTheme.textTheme.bodyMedium,
            ),
            SizedBox(height: 2.h),
            Container(
              padding: EdgeInsets.all(3.w),
              decoration: BoxDecoration(
                color: AppTheme.lightTheme.colorScheme.primary
                    .withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  CustomIconWidget(
                    iconName: 'library_music',
                    color: AppTheme.lightTheme.colorScheme.primary,
                    size: 5.w,
                  ),
                  SizedBox(width: 2.w),
                  Text(
                    '${category['songCount']} chants disponibles',
                    style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                      color: AppTheme.lightTheme.colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              'Fermer',
              style: TextStyle(
                color: AppTheme.lightTheme.colorScheme.primary,
              ),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              _handleCategoryTap(category);
            },
            child: const Text('Voir les chants'),
          ),
        ],
      ),
    );
  }

  void _handleSearchTap() {
    Navigator.pushNamed(context, '/search-screen');
  }

  void _handleBottomNavTap(int index) {
    if (index == _currentBottomNavIndex) return;

    setState(() {
      _currentBottomNavIndex = index;
    });

    switch (index) {
      case 0:
        // Already on categories screen
        break;
      case 1:
        Navigator.pushNamed(context, '/favorites-screen');
        break;
      case 2:
        Navigator.pushNamed(context, '/search-screen');
        break;
      case 3:
        // Navigate to settings (not implemented in this scope)
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Paramètres - Fonctionnalité à venir'),
            backgroundColor: AppTheme.lightTheme.colorScheme.primary,
            behavior: SnackBarBehavior.floating,
          ),
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      body: Column(
        children: [
          // Sticky Header
          CategoryHeaderWidget(
            onSearchTap: _handleSearchTap,
          ),

          // Main Content
          Expanded(
            child: _isLoading
                ? CategoryListWidget(
                    categories: const [],
                    onCategoryTap: _handleCategoryTap,
                    onCategoryLongPress: _handleCategoryLongPress,
                    onRefresh: _loadCategories,
                  )
                : CategoryListWidget(
                    categories: _categories,
                    onCategoryTap: _handleCategoryTap,
                    onCategoryLongPress: _handleCategoryLongPress,
                    onRefresh: _loadCategories,
                  ),
          ),
        ],
      ),

      // Bottom Navigation
      bottomNavigationBar: BottomNavigationWidget(
        currentIndex: _currentBottomNavIndex,
        onTap: _handleBottomNavTap,
      ),
    );
  }
}
