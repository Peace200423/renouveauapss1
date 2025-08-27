import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/bulk_actions_toolbar.dart';
import './widgets/favorite_song_card.dart';
import './widgets/favorites_empty_state.dart';
import './widgets/favorites_search_bar.dart';
import './widgets/favorites_sort_options.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({Key? key}) : super(key: key);

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen>
    with TickerProviderStateMixin {
  late TabController _tabController;
  List<Map<String, dynamic>> _allFavorites = [];
  List<Map<String, dynamic>> _filteredFavorites = [];
  List<String> _selectedSongIds = [];
  bool _isEditMode = false;
  bool _isLoading = true;
  String _searchQuery = '';
  FavoritesSortType _currentSort = FavoritesSortType.recentlyAdded;

  // Mock data for favorites
  final List<Map<String, dynamic>> _mockFavorites = [
    {
      "id": "1",
      "title": "Esprit Saint, descends sur nous",
      "category": "Prière",
      "lyrics":
          "Esprit Saint, descends sur nous\nComme la rosée du matin\nViens renouveler nos cœurs\nEt nous conduire sur ton chemin",
      "dateAdded": "2025-08-25T10:30:00.000Z",
    },
    {
      "id": "2",
      "title": "Jésus, je te loue",
      "category": "Louange",
      "lyrics":
          "Jésus, je te loue de tout mon cœur\nTu es mon Sauveur et mon Seigneur\nTa grâce m'accompagne chaque jour\nEt ton amour me donne la joie",
      "dateAdded": "2025-08-24T15:45:00.000Z",
    },
    {
      "id": "3",
      "title": "Marie, Mère de miséricorde",
      "category": "Marial",
      "lyrics":
          "Marie, Mère de miséricorde\nIntercède pour nous pécheurs\nGuide-nous vers ton Fils Jésus\nEt couvre-nous de ta tendresse",
      "dateAdded": "2025-08-23T09:15:00.000Z",
    },
    {
      "id": "4",
      "title": "Gloire à Dieu au plus haut des cieux",
      "category": "Liturgique",
      "lyrics":
          "Gloire à Dieu au plus haut des cieux\nEt paix sur la terre aux hommes qu'il aime\nNous te louons, nous te bénissons\nNous t'adorons, nous te glorifions",
      "dateAdded": "2025-08-22T18:20:00.000Z",
    },
    {
      "id": "5",
      "title": "Viens, Esprit Créateur",
      "category": "Prière",
      "lyrics":
          "Viens, Esprit Créateur nous visiter\nViens éclairer l'âme de tes fils\nEmplis nos cœurs de grâce et de clarté\nToi qui créas toute chose par ta voix",
      "dateAdded": "2025-08-21T14:10:00.000Z",
    },
  ];

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this, initialIndex: 3);
    _loadFavorites();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadFavorites() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final favoritesJson = prefs.getString('user_favorites');

      if (favoritesJson != null) {
        final List<dynamic> favoritesList = json.decode(favoritesJson);
        _allFavorites = favoritesList.cast<Map<String, dynamic>>();
      } else {
        // Use mock data for demonstration
        _allFavorites = List.from(_mockFavorites);
        await _saveFavorites();
      }

      _applyFiltersAndSort();
    } catch (e) {
      // Fallback to mock data
      _allFavorites = List.from(_mockFavorites);
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _saveFavorites() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final favoritesJson = json.encode(_allFavorites);
      await prefs.setString('user_favorites', favoritesJson);
    } catch (e) {
      // Handle error silently
    }
  }

  void _applyFiltersAndSort() {
    List<Map<String, dynamic>> filtered = List.from(_allFavorites);

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((song) {
        final title = (song['title'] as String? ?? '').toLowerCase();
        final lyrics = (song['lyrics'] as String? ?? '').toLowerCase();
        final category = (song['category'] as String? ?? '').toLowerCase();
        final query = _searchQuery.toLowerCase();

        return title.contains(query) ||
            lyrics.contains(query) ||
            category.contains(query);
      }).toList();
    }

    // Apply sorting
    switch (_currentSort) {
      case FavoritesSortType.recentlyAdded:
        filtered.sort((a, b) {
          final dateA = DateTime.tryParse(a['dateAdded'] as String? ?? '') ??
              DateTime.now();
          final dateB = DateTime.tryParse(b['dateAdded'] as String? ?? '') ??
              DateTime.now();
          return dateB.compareTo(dateA);
        });
        break;
      case FavoritesSortType.alphabetical:
        filtered.sort((a, b) {
          final titleA = (a['title'] as String? ?? '').toLowerCase();
          final titleB = (b['title'] as String? ?? '').toLowerCase();
          return titleA.compareTo(titleB);
        });
        break;
      case FavoritesSortType.category:
        filtered.sort((a, b) {
          final categoryA = (a['category'] as String? ?? '').toLowerCase();
          final categoryB = (b['category'] as String? ?? '').toLowerCase();
          final comparison = categoryA.compareTo(categoryB);
          if (comparison == 0) {
            final titleA = (a['title'] as String? ?? '').toLowerCase();
            final titleB = (b['title'] as String? ?? '').toLowerCase();
            return titleA.compareTo(titleB);
          }
          return comparison;
        });
        break;
    }

    setState(() {
      _filteredFavorites = filtered;
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
    _applyFiltersAndSort();
  }

  void _onSortChanged(FavoritesSortType sortType) {
    setState(() {
      _currentSort = sortType;
    });
    _applyFiltersAndSort();
  }

  void _toggleEditMode() {
    setState(() {
      _isEditMode = !_isEditMode;
      if (!_isEditMode) {
        _selectedSongIds.clear();
      }
    });
  }

  void _onSongSelectionChanged(String songId, bool? isSelected) {
    setState(() {
      if (isSelected == true) {
        _selectedSongIds.add(songId);
      } else {
        _selectedSongIds.remove(songId);
      }
    });
  }

  void _selectAllSongs() {
    setState(() {
      _selectedSongIds =
          _filteredFavorites.map((song) => song['id'] as String).toList();
    });
  }

  void _deselectAllSongs() {
    setState(() {
      _selectedSongIds.clear();
    });
  }

  Future<void> _removeSongFromFavorites(String songId) async {
    final confirmed = await _showRemoveConfirmationDialog(context, 1);
    if (confirmed == true) {
      setState(() {
        _allFavorites.removeWhere((song) => song['id'] == songId);
        _selectedSongIds.remove(songId);
      });
      await _saveFavorites();
      _applyFiltersAndSort();
    }
  }

  Future<void> _removeSelectedSongs() async {
    if (_selectedSongIds.isEmpty) return;

    final confirmed =
        await _showRemoveConfirmationDialog(context, _selectedSongIds.length);
    if (confirmed == true) {
      setState(() {
        _allFavorites
            .removeWhere((song) => _selectedSongIds.contains(song['id']));
        _selectedSongIds.clear();
      });
      await _saveFavorites();
      _applyFiltersAndSort();
    }
  }

  Future<bool?> _showRemoveConfirmationDialog(BuildContext context, int count) {
    return showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Confirmer la suppression',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              color: AppTheme.textPrimaryLight,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: Text(
            count == 1
                ? 'Êtes-vous sûr de vouloir retirer ce chant de vos favoris ?'
                : 'Êtes-vous sûr de vouloir retirer ces $count chants de vos favoris ?',
            style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
              color: AppTheme.textSecondaryLight,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(
                'Annuler',
                style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                  color: AppTheme.textSecondaryLight,
                ),
              ),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(context).pop(true),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: Text(
                'Supprimer',
                style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _shareSelectedSongs() {
    if (_selectedSongIds.isEmpty) return;

    final selectedSongs = _filteredFavorites
        .where((song) => _selectedSongIds.contains(song['id']))
        .toList();

    final shareText = selectedSongs.map((song) {
      return '${song['title']}\nCatégorie: ${song['category']}\n\n${song['lyrics']}';
    }).join('\n\n---\n\n');

    // In a real app, you would use the share package here
    // For now, we'll show a dialog with the text
    _showShareDialog(context, shareText);
  }

  void _showShareDialog(BuildContext context, String text) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            'Partager les chants',
            style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
              color: AppTheme.textPrimaryLight,
              fontWeight: FontWeight.w600,
            ),
          ),
          content: SingleChildScrollView(
            child: Text(
              text,
              style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
                color: AppTheme.textSecondaryLight,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(
                'Fermer',
                style: AppTheme.lightTheme.textTheme.labelLarge?.copyWith(
                  color: AppTheme.lightTheme.colorScheme.primary,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showSongContextMenu(BuildContext context, Map<String, dynamic> song) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Container(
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
              Text(
                song['title'] as String? ?? 'Titre inconnu',
                style: AppTheme.lightTheme.textTheme.titleMedium?.copyWith(
                  color: AppTheme.textPrimaryLight,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: 3.h),
              _buildContextMenuItem(
                icon: 'visibility',
                title: 'Voir les détails',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/song-detail-screen');
                },
              ),
              _buildContextMenuItem(
                icon: 'favorite',
                title: 'Retirer des favoris',
                onTap: () {
                  Navigator.pop(context);
                  _removeSongFromFavorites(song['id'] as String);
                },
                isDestructive: true,
              ),
              _buildContextMenuItem(
                icon: 'share',
                title: 'Partager le chant',
                onTap: () {
                  Navigator.pop(context);
                  _shareSelectedSongs();
                },
              ),
              _buildContextMenuItem(
                icon: 'category',
                title: 'Voir la catégorie',
                onTap: () {
                  Navigator.pop(context);
                  Navigator.pushNamed(context, '/song-list-screen');
                },
              ),
              SizedBox(height: 2.h),
            ],
          ),
        );
      },
    );
  }

  Widget _buildContextMenuItem({
    required String icon,
    required String title,
    required VoidCallback onTap,
    bool isDestructive = false,
  }) {
    return ListTile(
      leading: CustomIconWidget(
        iconName: icon,
        color: isDestructive ? Colors.red : AppTheme.textSecondaryLight,
        size: 24,
      ),
      title: Text(
        title,
        style: AppTheme.lightTheme.textTheme.bodyMedium?.copyWith(
          color: isDestructive ? Colors.red : AppTheme.textPrimaryLight,
          fontWeight: FontWeight.w500,
        ),
      ),
      onTap: onTap,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
    );
  }

  Future<void> _refreshFavorites() async {
    await _loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.colorScheme.primary,
        foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
        title: Text(
          'Mes Favoris',
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            color: AppTheme.lightTheme.colorScheme.onPrimary,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          if (_allFavorites.isNotEmpty)
            IconButton(
              onPressed: _toggleEditMode,
              icon: CustomIconWidget(
                iconName: _isEditMode ? 'close' : 'edit',
                color: AppTheme.lightTheme.colorScheme.onPrimary,
                size: 24,
              ),
              tooltip: _isEditMode ? 'Annuler' : 'Modifier',
            ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              icon: CustomIconWidget(
                iconName: 'home',
                color: AppTheme.lightTheme.colorScheme.onPrimary,
                size: 20,
              ),
              text: 'Accueil',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'category',
                color: AppTheme.lightTheme.colorScheme.onPrimary,
                size: 20,
              ),
              text: 'Catégories',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'library_music',
                color: AppTheme.lightTheme.colorScheme.onPrimary,
                size: 20,
              ),
              text: 'Chants',
            ),
            Tab(
              icon: Stack(
                children: [
                  CustomIconWidget(
                    iconName: 'favorite',
                    color: AppTheme.lightTheme.colorScheme.onPrimary,
                    size: 20,
                  ),
                  if (_allFavorites.isNotEmpty)
                    Positioned(
                      right: 0,
                      top: 0,
                      child: Container(
                        padding: const EdgeInsets.all(2),
                        decoration: BoxDecoration(
                          color: Colors.red,
                          borderRadius: BorderRadius.circular(8),
                        ),
                        constraints: const BoxConstraints(
                          minWidth: 16,
                          minHeight: 16,
                        ),
                        child: Text(
                          '${_allFavorites.length}',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              ),
              text: 'Favoris',
            ),
            Tab(
              icon: CustomIconWidget(
                iconName: 'search',
                color: AppTheme.lightTheme.colorScheme.onPrimary,
                size: 20,
              ),
              text: 'Recherche',
            ),
          ],
          labelColor: AppTheme.lightTheme.colorScheme.onPrimary,
          unselectedLabelColor:
              AppTheme.lightTheme.colorScheme.onPrimary.withValues(alpha: 0.7),
          indicatorColor: AppTheme.lightTheme.colorScheme.onPrimary,
          labelStyle: AppTheme.lightTheme.textTheme.bodySmall?.copyWith(
            fontWeight: FontWeight.w500,
          ),
          unselectedLabelStyle: AppTheme.lightTheme.textTheme.bodySmall,
          onTap: (index) {
            if (index != 3) {
              // Navigate to other screens based on tab index
              switch (index) {
                case 0:
                  Navigator.pushNamed(context, '/splash-screen');
                  break;
                case 1:
                  Navigator.pushNamed(context, '/category-browse-screen');
                  break;
                case 2:
                  Navigator.pushNamed(context, '/song-list-screen');
                  break;
                case 4:
                  Navigator.pushNamed(context, '/search-screen');
                  break;
              }
            }
          },
        ),
      ),
      body: _isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : _allFavorites.isEmpty
              ? FavoritesEmptyState(
                  onBrowseCategories: () {
                    Navigator.pushNamed(context, '/category-browse-screen');
                  },
                )
              : Column(
                  children: [
                    FavoritesSearchBar(
                      onSearchChanged: _onSearchChanged,
                      initialValue: _searchQuery,
                    ),
                    FavoritesSortOptions(
                      selectedSort: _currentSort,
                      onSortChanged: _onSortChanged,
                    ),
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: _refreshFavorites,
                        color: AppTheme.lightTheme.colorScheme.primary,
                        child: _filteredFavorites.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: EdgeInsets.all(8.w),
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      CustomIconWidget(
                                        iconName: 'search_off',
                                        color: AppTheme.textDisabledLight,
                                        size: 15.w,
                                      ),
                                      SizedBox(height: 2.h),
                                      Text(
                                        'Aucun résultat trouvé',
                                        style: AppTheme
                                            .lightTheme.textTheme.titleMedium
                                            ?.copyWith(
                                          color: AppTheme.textSecondaryLight,
                                        ),
                                      ),
                                      SizedBox(height: 1.h),
                                      Text(
                                        'Essayez de modifier votre recherche ou vos filtres',
                                        style: AppTheme
                                            .lightTheme.textTheme.bodyMedium
                                            ?.copyWith(
                                          color: AppTheme.textDisabledLight,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : ListView.builder(
                                padding: EdgeInsets.only(
                                  bottom: _isEditMode ? 20.h : 2.h,
                                ),
                                itemCount: _filteredFavorites.length,
                                itemBuilder: (context, index) {
                                  final song = _filteredFavorites[index];
                                  final songId = song['id'] as String;

                                  return FavoriteSongCard(
                                    song: song,
                                    isEditMode: _isEditMode,
                                    isSelected:
                                        _selectedSongIds.contains(songId),
                                    onTap: () {
                                      Navigator.pushNamed(
                                          context, '/song-detail-screen');
                                    },
                                    onRemove: () {
                                      _removeSongFromFavorites(songId);
                                    },
                                    onSelectionChanged: (isSelected) {
                                      _onSongSelectionChanged(
                                          songId, isSelected);
                                    },
                                    onLongPress: () {
                                      if (!_isEditMode) {
                                        _showSongContextMenu(context, song);
                                      }
                                    },
                                  );
                                },
                              ),
                      ),
                    ),
                  ],
                ),
      bottomSheet: _isEditMode && _allFavorites.isNotEmpty
          ? BulkActionsToolbar(
              selectedCount: _selectedSongIds.length,
              isAllSelected:
                  _selectedSongIds.length == _filteredFavorites.length,
              onRemoveSelected: _removeSelectedSongs,
              onShareAll: _shareSelectedSongs,
              onSelectAll: _selectAllSongs,
              onDeselectAll: _deselectAllSongs,
            )
          : null,
      floatingActionButton: !_isEditMode && _allFavorites.isEmpty
          ? null
          : !_isEditMode
              ? FloatingActionButton(
                  onPressed: () {
                    Navigator.pushNamed(context, '/category-browse-screen');
                  },
                  backgroundColor: AppTheme.lightTheme.colorScheme.primary,
                  foregroundColor: AppTheme.lightTheme.colorScheme.onPrimary,
                  child: CustomIconWidget(
                    iconName: 'add',
                    color: AppTheme.lightTheme.colorScheme.onPrimary,
                    size: 24,
                  ),
                  tooltip: 'Ajouter des chants',
                )
              : null,
    );
  }
}
