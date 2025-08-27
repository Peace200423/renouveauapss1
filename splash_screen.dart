import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/animated_cross_widget.dart';
import './widgets/app_title_widget.dart';
import './widgets/loading_indicator_widget.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String _loadingText = 'Initialisation...';
  bool _hasError = false;

  // Mock song database data
  final List<Map<String, dynamic>> _mockCategories = [
    {
      "id": 1,
      "name": "Louange et Adoration",
      "description": "Chants de louange pour élever nos cœurs vers Dieu",
      "songCount": 45,
      "color": "#8B4513",
      "icon": "music_note"
    },
    {
      "id": 2,
      "name": "Prière Charismatique",
      "description": "Chants pour la prière dans l'Esprit Saint",
      "songCount": 32,
      "color": "#B8860B",
      "icon": "favorite"
    },
    {
      "id": 3,
      "name": "Eucharistie",
      "description": "Chants pour la célébration eucharistique",
      "songCount": 28,
      "color": "#654321",
      "icon": "church"
    },
    {
      "id": 4,
      "name": "Marie et Saints",
      "description": "Chants dédiés à la Vierge Marie et aux saints",
      "songCount": 24,
      "color": "#8B4513",
      "icon": "star"
    },
    {
      "id": 5,
      "name": "Temps Liturgiques",
      "description": "Chants pour Avent, Carême, Pâques et autres temps",
      "songCount": 38,
      "color": "#B8860B",
      "icon": "calendar_today"
    }
  ];

  final List<Map<String, dynamic>> _mockSongs = [
    {
      "id": 1,
      "title": "Gloire à Dieu au plus haut des cieux",
      "categoryId": 1,
      "lyrics":
          """Gloire à Dieu au plus haut des cieux Et paix sur la terre aux hommes qu'il aime Nous te louons, nous te bénissons Nous t'adorons, nous te glorifions Refrain: Gloire à toi, Seigneur notre Dieu Gloire à toi, Roi du ciel Gloire à toi, Père tout-puissant Pour les siècles des siècles Seigneur Dieu, Agneau de Dieu Le Fils du Père Toi qui enlèves le péché du monde Prends pitié de nous""",
      "author": "Liturgie Catholique",
      "isFavorite": false,
      "lastViewed": null
    },
    {
      "id": 2,
      "title": "Viens Esprit Saint",
      "categoryId": 2,
      "lyrics":
          """Viens Esprit Saint, viens dans nos cœurs Viens nous remplir de ta lumière Viens Esprit Saint, viens nous guider Sur le chemin de vérité Refrain: Esprit de Dieu, souffle de vie Esprit d'amour, esprit de paix Viens transformer nos cœurs de pierre En cœurs de chair pour t'aimer Toi qui reposes sur le Christ Toi qui l'as oint de ta puissance Viens nous donner tes dons sacrés Pour témoigner de l'espérance""",
      "author": "Renouveau Charismatique",
      "isFavorite": true,
      "lastViewed": DateTime.now().subtract(Duration(hours: 2))
    }
  ];

  @override
  void initState() {
    super.initState();
    _initializeApp();
  }

  Future<void> _initializeApp() async {
    try {
      // Step 1: Initialize database
      setState(() {
        _loadingText = 'Chargement de la base de données...';
      });
      await _initializeDatabase();
      await Future.delayed(const Duration(milliseconds: 800));

      // Step 2: Load user preferences
      setState(() {
        _loadingText = 'Chargement des préférences...';
      });
      await _loadUserPreferences();
      await Future.delayed(const Duration(milliseconds: 600));

      // Step 3: Prepare favorites collection
      setState(() {
        _loadingText = 'Préparation des favoris...';
      });
      await _prepareFavoritesCollection();
      await Future.delayed(const Duration(milliseconds: 500));

      // Step 4: Validate data integrity
      setState(() {
        _loadingText = 'Validation des données...';
      });
      await _validateDataIntegrity();
      await Future.delayed(const Duration(milliseconds: 400));

      // Step 5: Complete initialization
      setState(() {
        _loadingText = 'Finalisation...';
      });
      await Future.delayed(const Duration(milliseconds: 300));

      // Navigate to Category Browse screen
      if (mounted) {
        Navigator.pushReplacementNamed(context, '/category-browse-screen');
      }
    } catch (e) {
      setState(() {
        _hasError = true;
        _loadingText = 'Erreur lors du chargement';
      });
      _showErrorDialog();
    }
  }

  Future<void> _initializeDatabase() async {
    try {
      // Simulate database initialization with mock data
      final prefs = await SharedPreferences.getInstance();

      // Store mock categories
      final categoriesJson = _mockCategories
          .map((category) => {
                'id': category['id'],
                'name': category['name'],
                'description': category['description'],
                'songCount': category['songCount'],
                'color': category['color'],
                'icon': category['icon']
              })
          .toList();

      await prefs.setString('categories_data', categoriesJson.toString());

      // Store mock songs
      final songsJson = _mockSongs
          .map((song) => {
                'id': song['id'],
                'title': song['title'],
                'categoryId': song['categoryId'],
                'lyrics': song['lyrics'],
                'author': song['author'],
                'isFavorite': song['isFavorite'],
                'lastViewed': song['lastViewed']?.millisecondsSinceEpoch
              })
          .toList();

      await prefs.setString('songs_data', songsJson.toString());
      await prefs.setBool('database_initialized', true);
    } catch (e) {
      throw Exception('Erreur d\'initialisation de la base de données');
    }
  }

  Future<void> _loadUserPreferences() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Load or set default preferences
      if (!prefs.containsKey('font_size')) {
        await prefs.setDouble('font_size', 16.0);
      }

      if (!prefs.containsKey('night_mode')) {
        await prefs.setBool('night_mode', false);
      }

      if (!prefs.containsKey('last_category')) {
        await prefs.setInt('last_category', 1);
      }

      if (!prefs.containsKey('app_version')) {
        await prefs.setString('app_version', '1.0.0');
      }
    } catch (e) {
      throw Exception('Erreur de chargement des préférences');
    }
  }

  Future<void> _prepareFavoritesCollection() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Initialize favorites list if not exists
      if (!prefs.containsKey('favorites_list')) {
        final favoriteSongs = _mockSongs
            .where((song) => song['isFavorite'] == true)
            .map((song) => song['id'])
            .toList();
        await prefs.setStringList('favorites_list',
            favoriteSongs.map((id) => id.toString()).toList());
      }

      // Initialize recently viewed
      if (!prefs.containsKey('recently_viewed')) {
        await prefs.setStringList('recently_viewed', []);
      }
    } catch (e) {
      throw Exception('Erreur de préparation des favoris');
    }
  }

  Future<void> _validateDataIntegrity() async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Check if essential data exists
      final hasCategories = prefs.containsKey('categories_data');
      final hasSongs = prefs.containsKey('songs_data');
      final isInitialized = prefs.getBool('database_initialized') ?? false;

      if (!hasCategories || !hasSongs || !isInitialized) {
        throw Exception('Données corrompues détectées');
      }

      // Validate data structure
      final categoriesData = prefs.getString('categories_data');
      final songsData = prefs.getString('songs_data');

      if (categoriesData == null || songsData == null) {
        throw Exception('Structure de données invalide');
      }
    } catch (e) {
      throw Exception('Erreur de validation des données');
    }
  }

  void _showErrorDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: AppTheme.lightTheme.colorScheme.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(2.w),
          ),
          title: Row(
            children: [
              CustomIconWidget(
                iconName: 'error_outline',
                color: AppTheme.lightTheme.colorScheme.error,
                size: 6.w,
              ),
              SizedBox(width: 2.w),
              Expanded(
                child: Text(
                  'Erreur d\'initialisation',
                  style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          content: Text(
            'Une erreur s\'est produite lors du chargement de l\'application. Veuillez réessayer.',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.lightTheme.colorScheme.onSurface,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _hasError = false;
                  _loadingText = 'Nouvelle tentative...';
                });
                _initializeApp();
              },
              child: Text(
                'Réessayer',
                style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.colorScheme.secondary,
      body: SafeArea(
        child: Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                AppTheme.lightTheme.colorScheme.secondary,
                AppTheme.lightTheme.colorScheme.secondary
                    .withValues(alpha: 0.9),
                AppTheme.lightTheme.colorScheme.surface,
              ],
            ),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Spacer to push content to center
              const Spacer(flex: 2),

              // Animated Cross Symbol
              const AnimatedCrossWidget(),

              SizedBox(height: 6.h),

              // App Title
              const AppTitleWidget(),

              // Spacer
              const Spacer(flex: 1),

              // Loading Indicator
              _hasError
                  ? Container()
                  : LoadingIndicatorWidget(
                      loadingText: _loadingText,
                    ),

              // Bottom spacer
              const Spacer(flex: 2),

              // Version info
              Padding(
                padding: EdgeInsets.only(bottom: 4.h),
                child: Text(
                  'Version 1.0.0',
                  style: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
                    color: AppTheme.lightTheme.colorScheme.onSurface
                        .withValues(alpha: 0.5),
                    fontSize: 10.sp,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
