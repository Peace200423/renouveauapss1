import 'package:flutter/material.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/empty_search_widget.dart';
import './widgets/recent_searches_widget.dart';
import './widgets/search_bar_widget.dart';
import './widgets/search_filters_widget.dart';
import './widgets/search_result_card_widget.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({Key? key}) : super(key: key);

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen>
    with TickerProviderStateMixin {
  late TextEditingController _searchController;
  late TabController _tabController;

  String _currentSearchTerm = '';
  List<String> _recentSearches = [];
  List<Map<String, dynamic>> _searchResults = [];
  bool _isLoading = false;

  // Filter states
  String? _selectedCategory;
  bool _favoritesOnly = false;
  bool _exactMatch = false;

  // Mock data
  final List<String> _categories = [
    'Louange',
    'Adoration',
    'Prière',
    'Communion',
    'Évangélisation',
    'Jeunesse',
    'Mariage',
    'Funérailles',
  ];

  final List<String> _searchSuggestions = [
    'Alléluia',
    'Jésus',
    'Esprit Saint',
    'Marie',
    'Paix',
    'Amour',
    'Gloire',
    'Hosanna',
  ];

  final List<Map<String, dynamic>> _allSongs = [
    {
      "id": 1,
      "title": "Alléluia, Gloire à Dieu",
      "category": "Louange",
      "lyrics":
          """Alléluia, gloire à Dieu au plus haut des cieux Et paix sur la terre aux hommes qu'il aime Nous te louons, nous te bénissons Nous t'adorons, nous te glorifions Nous te rendons grâce pour ton immense gloire""",
      "isFavorite": true,
    },
    {
      "id": 2,
      "title": "Esprit de Dieu, souffle de vie",
      "category": "Prière",
      "lyrics":
          """Esprit de Dieu, souffle de vie Esprit de Dieu, souffle de feu Viens nous brûler de ton amour Viens nous combler de ta présence Esprit Saint, viens en nous""",
      "isFavorite": false,
    },
    {
      "id": 3,
      "title": "Marie, Mère de Miséricorde",
      "category": "Adoration",
      "lyrics":
          """Marie, Mère de Miséricorde Refuge des pécheurs Consolatrice des affligés Prie pour nous pauvres pécheurs Maintenant et à l'heure de notre mort""",
      "isFavorite": true,
    },
    {
      "id": 4,
      "title": "Jésus, mon Sauveur",
      "category": "Évangélisation",
      "lyrics":
          """Jésus, mon Sauveur et mon Roi Tu es le chemin, la vérité, la vie En toi j'ai trouvé la paix En toi j'ai trouvé l'amour Jésus, tu es ma joie""",
      "isFavorite": false,
    },
    {
      "id": 5,
      "title": "Hosanna au plus haut des cieux",
      "category": "Louange",
      "lyrics":
          """Hosanna au plus haut des cieux Béni soit celui qui vient Au nom du Seigneur Hosanna, hosanna Gloire à Dieu notre Père""",
      "isFavorite": true,
    },
    {
      "id": 6,
      "title": "Viens Esprit Saint",
      "category": "Prière",
      "lyrics":
          """Viens Esprit Saint, en nos cœurs Et envoie du haut du ciel Un rayon de ta lumière Viens en nous, Père des pauvres Viens, dispensateur des dons""",
      "isFavorite": false,
    },
    {
      "id": 7,
      "title": "Paix du Christ",
      "category": "Communion",
      "lyrics":
          """La paix du Christ soit avec vous La paix du Christ dans vos cœurs Que sa joie vous accompagne Que son amour vous guide Paix du Christ, paix du monde""",
      "isFavorite": false,
    },
    {
      "id": 8,
      "title": "Jeunes et Joyeux",
      "category": "Jeunesse",
      "lyrics":
          """Jeunes et joyeux, nous chantons L'amour de Dieu pour nous Jeunes et forts, nous marchons Sur les pas de Jésus Alléluia, nous sommes à toi""",
      "isFavorite": true,
    },
  ];

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController();
    _tabController = TabController(length: 2, vsync: this, initialIndex: 1);
    _loadRecentSearches();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _loadRecentSearches() {
    // Simulate loading recent searches from SharedPreferences
    setState(() {
      _recentSearches = ['Alléluia', 'Esprit Saint', 'Marie'];
    });
  }

  void _performSearch(String searchTerm) {
    if (searchTerm.trim().isEmpty) {
      setState(() {
        _searchResults = [];
        _currentSearchTerm = '';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _currentSearchTerm = searchTerm.trim();
    });

    // Add to recent searches
    if (!_recentSearches.contains(searchTerm.trim())) {
      setState(() {
        _recentSearches.insert(0, searchTerm.trim());
        if (_recentSearches.length > 10) {
          _recentSearches = _recentSearches.take(10).toList();
        }
      });
    }

    // Simulate database search with delay
    Future.delayed(const Duration(milliseconds: 300), () {
      final List<Map<String, dynamic>> results =
          _filterSongs(searchTerm.trim());

      setState(() {
        _searchResults = results;
        _isLoading = false;
      });
    });
  }

  List<Map<String, dynamic>> _filterSongs(String searchTerm) {
    List<Map<String, dynamic>> filteredSongs = _allSongs.where((song) {
      // Category filter
      if (_selectedCategory != null && song['category'] != _selectedCategory) {
        return false;
      }

      // Favorites filter
      if (_favoritesOnly && !(song['isFavorite'] as bool)) {
        return false;
      }

      // Search term filter
      final String title = (song['title'] as String).toLowerCase();
      final String lyrics = (song['lyrics'] as String).toLowerCase();
      final String category = (song['category'] as String).toLowerCase();
      final String lowerSearchTerm = searchTerm.toLowerCase();

      if (_exactMatch) {
        return title.contains(lowerSearchTerm) ||
            lyrics.contains(lowerSearchTerm) ||
            category.contains(lowerSearchTerm);
      } else {
        // Fuzzy search - split search term into words
        final List<String> searchWords = lowerSearchTerm.split(' ');
        return searchWords.every((word) =>
            title.contains(word) ||
            lyrics.contains(word) ||
            category.contains(word));
      }
    }).toList();

    return filteredSongs;
  }

  void _clearSearch() {
    _searchController.clear();
    setState(() {
      _currentSearchTerm = '';
      _searchResults = [];
    });
  }

  void _onVoiceSearch() {
    // Simulate voice search functionality
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Recherche vocale non disponible',
          style: AppTheme.lightTheme.snackBarTheme.contentTextStyle,
        ),
        backgroundColor: AppTheme.lightTheme.snackBarTheme.backgroundColor,
      ),
    );
  }

  void _deleteRecentSearch(String search) {
    setState(() {
      _recentSearches.remove(search);
    });
  }

  void _showFilters() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => SearchFiltersWidget(
        categories: _categories,
        selectedCategory: _selectedCategory,
        favoritesOnly: _favoritesOnly,
        exactMatch: _exactMatch,
        onCategoryChanged: (category) {
          setState(() {
            _selectedCategory = category;
          });
          if (_currentSearchTerm.isNotEmpty) {
            _performSearch(_currentSearchTerm);
          }
        },
        onFavoritesOnlyChanged: (value) {
          setState(() {
            _favoritesOnly = value;
          });
          if (_currentSearchTerm.isNotEmpty) {
            _performSearch(_currentSearchTerm);
          }
        },
        onExactMatchChanged: (value) {
          setState(() {
            _exactMatch = value;
          });
          if (_currentSearchTerm.isNotEmpty) {
            _performSearch(_currentSearchTerm);
          }
        },
      ),
    );
  }

  void _toggleFavorite(Map<String, dynamic> song) {
    setState(() {
      song['isFavorite'] = !(song['isFavorite'] as bool);
    });

    // Update the song in the main list
    final int index = _allSongs.indexWhere((s) => s['id'] == song['id']);
    if (index != -1) {
      _allSongs[index]['isFavorite'] = song['isFavorite'];
    }
  }

  void _navigateToSongDetail(Map<String, dynamic> song) {
    Navigator.pushNamed(
      context,
      '/song-detail-screen',
      arguments: {
        'song': song,
        'searchTerm': _currentSearchTerm,
      },
    );
  }

  void _onSuggestionTap(String suggestion) {
    _searchController.text = suggestion;
    _performSearch(suggestion);
  }

  void _onRecentSearchTap(String search) {
    _searchController.text = search;
    _performSearch(search);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.lightTheme.scaffoldBackgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.lightTheme.appBarTheme.backgroundColor,
        elevation: AppTheme.lightTheme.appBarTheme.elevation,
        leading: GestureDetector(
          onTap: () => Navigator.pop(context),
          child: Padding(
            padding: EdgeInsets.all(4.w),
            child: CustomIconWidget(
              iconName: 'arrow_back',
              color: AppTheme.lightTheme.appBarTheme.foregroundColor!,
              size: 6.w,
            ),
          ),
        ),
        title: Text(
          'Recherche',
          style: AppTheme.lightTheme.appBarTheme.titleTextStyle,
        ),
        actions: [
          GestureDetector(
            onTap: _showFilters,
            child: Padding(
              padding: EdgeInsets.all(4.w),
              child: CustomIconWidget(
                iconName: 'tune',
                color: AppTheme.lightTheme.appBarTheme.foregroundColor!,
                size: 6.w,
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          tabs: const [
            Tab(text: 'Parcourir'),
            Tab(text: 'Recherche'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          // Browse tab (placeholder)
          Center(
            child: Text(
              'Parcourir les catégories',
              style: AppTheme.lightTheme.textTheme.bodyLarge,
            ),
          ),
          // Search tab
          Column(
            children: [
              SearchBarWidget(
                controller: _searchController,
                onChanged: _performSearch,
                onClear: _clearSearch,
                onVoiceSearch: _onVoiceSearch,
                showClearButton: _currentSearchTerm.isNotEmpty,
              ),
              if (_currentSearchTerm.isEmpty && _recentSearches.isNotEmpty) ...[
                SizedBox(height: 2.h),
                RecentSearchesWidget(
                  recentSearches: _recentSearches,
                  onSearchTap: _onRecentSearchTap,
                  onDeleteSearch: _deleteRecentSearch,
                ),
              ],
              Expanded(
                child: _isLoading
                    ? Center(
                        child: CircularProgressIndicator(
                          color: AppTheme.lightTheme.colorScheme.primary,
                        ),
                      )
                    : _currentSearchTerm.isEmpty || _searchResults.isEmpty
                        ? EmptySearchWidget(
                            searchTerm: _currentSearchTerm,
                            suggestions: _searchSuggestions,
                            onSuggestionTap: _onSuggestionTap,
                          )
                        : RefreshIndicator(
                            onRefresh: () async {
                              _clearSearch();
                            },
                            child: ListView.builder(
                              padding: EdgeInsets.only(bottom: 2.h),
                              itemCount: _searchResults.length,
                              itemBuilder: (context, index) {
                                final song = _searchResults[index];
                                return SearchResultCardWidget(
                                  song: song,
                                  searchTerm: _currentSearchTerm,
                                  onTap: () => _navigateToSongDetail(song),
                                  onFavoriteToggle: () => _toggleFavorite(song),
                                );
                              },
                            ),
                          ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
