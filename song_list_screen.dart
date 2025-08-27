import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sizer/sizer.dart';

import '../../core/app_export.dart';
import './widgets/empty_state_widget.dart';
import './widgets/search_bar_widget.dart';
import './widgets/song_card_widget.dart';
import './widgets/sort_header_widget.dart';

class SongListScreen extends StatefulWidget {
  const SongListScreen({Key? key}) : super(key: key);

  @override
  State<SongListScreen> createState() => _SongListScreenState();
}

class _SongListScreenState extends State<SongListScreen> {
  bool _isSearchVisible = false;
  bool _isAlphabeticalSort = false;
  String _searchQuery = '';
  List<int> _favoriteIds = [];
  String _categoryName = 'Chants de Louange';

  // Mock data for songs in the selected category
  final List<Map<String, dynamic>> _allSongs = [
    {
      "id": 1,
      "title": "Gloire à Dieu dans les hauteurs",
      "firstLine":
          "Gloire à Dieu dans les hauteurs, paix sur la terre aux hommes...",
      "lyrics":
          """Gloire à Dieu dans les hauteurs, Paix sur la terre aux hommes qu'il aime. Nous te louons, nous te bénissons, Nous t'adorons, nous te glorifions. Refrain: Seigneur Dieu, Roi du ciel, Dieu le Père tout-puissant, Seigneur, Fils unique, Jésus Christ, Seigneur Dieu, Agneau de Dieu, le Fils du Père.""",
      "category": "Chants de Louange",
      "number": 1,
    },
    {
      "id": 2,
      "title": "Esprit Saint, souffle de vie",
      "firstLine": "Esprit Saint, souffle de vie, viens en nous...",
      "lyrics":
          """Esprit Saint, souffle de vie, Viens en nous, transforme nos cœurs. Esprit Saint, feu qui purifie, Embrase-nous de ton amour. Refrain: Viens, Esprit Saint, viens en nos cœurs, Viens, Esprit Saint, sois notre force. Viens, Esprit Saint, guide nos pas, Vers le Père qui nous attend.""",
      "category": "Chants de Louange",
      "number": 2,
    },
    {
      "id": 3,
      "title": "Jésus, mon Sauveur",
      "firstLine": "Jésus, mon Sauveur, tu es ma lumière...",
      "lyrics":
          """Jésus, mon Sauveur, tu es ma lumière, Dans les ténèbres tu me guides. Jésus, mon Sauveur, tu es ma prière, En toi mon âme trouve la paix. Refrain: Tu es le chemin, la vérité, la vie, Nul ne va au Père que par toi. Tu es le chemin, la vérité, la vie, En toi j'ai trouvé mon roi.""",
      "category": "Chants de Louange",
      "number": 3,
    },
    {
      "id": 4,
      "title": "Marie, Mère de miséricorde",
      "firstLine": "Marie, Mère de miséricorde, prie pour nous...",
      "lyrics":
          """Marie, Mère de miséricorde, Prie pour nous pauvres pécheurs. Marie, Mère de l'espérance, Guide-nous vers ton Fils Jésus. Refrain: Ave Maria, pleine de grâce, Le Seigneur est avec toi. Ave Maria, Mère bénie, Prie pour nous maintenant.""",
      "category": "Chants de Louange",
      "number": 4,
    },
    {
      "id": 5,
      "title": "Alléluia, le Seigneur règne",
      "firstLine": "Alléluia, le Seigneur règne, chantons sa gloire...",
      "lyrics":
          """Alléluia, le Seigneur règne, Chantons sa gloire éternellement. Alléluia, le Seigneur règne, Il est notre Dieu tout-puissant. Refrain: Alléluia, alléluia, Gloire au Père et au Fils. Alléluia, alléluia, Et au Saint-Esprit.""",
      "category": "Chants de Louange",
      "number": 5,
    },
    {
      "id": 6,
      "title": "Béni soit le nom du Seigneur",
      "firstLine": "Béni soit le nom du Seigneur, maintenant et à jamais...",
      "lyrics":
          """Béni soit le nom du Seigneur, Maintenant et à jamais. Béni soit le nom du Seigneur, Du levant au couchant. Refrain: Louez le nom du Seigneur, Vous tous ses serviteurs. Louez le nom du Seigneur, Il est digne de louange.""",
      "category": "Chants de Louange",
      "number": 6,
    },
    {
      "id": 7,
      "title": "Dieu nous a aimés le premier",
      "firstLine": "Dieu nous a aimés le premier, son amour est éternel...",
      "lyrics":
          """Dieu nous a aimés le premier, Son amour est éternel. Dieu nous a aimés le premier, Il nous donne la vie. Refrain: Amour de Dieu, source de vie, Amour de Dieu, notre espoir. Amour de Dieu, force et paix, En toi nous trouvons la joie.""",
      "category": "Chants de Louange",
      "number": 7,
    },
    {
      "id": 8,
      "title": "Venez, adorons le Seigneur",
      "firstLine": "Venez, adorons le Seigneur, prosternons-nous devant lui...",
      "lyrics":
          """Venez, adorons le Seigneur, Prosternons-nous devant lui. Venez, adorons le Seigneur, Il est notre créateur. Refrain: Il est notre Dieu et Seigneur, Nous sommes son peuple. Il est notre Dieu et Seigneur, Le troupeau qu'il conduit.""",
      "category": "Chants de Louange",
      "number": 8,
    },
  ];

  List<Map<String, dynamic>> get _filteredSongs {
    List<Map<String, dynamic>> filtered = _allSongs;

    // Apply search filter
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((song) {
        final title = (song['title'] as String? ?? '').toLowerCase();
        final firstLine = (song['firstLine'] as String? ?? '').toLowerCase();
        final lyrics = (song['lyrics'] as String? ?? '').toLowerCase();
        final query = _searchQuery.toLowerCase();

        return title.contains(query) ||
            firstLine.contains(query) ||
            lyrics.contains(query);
      }).toList();
    }

    // Apply sorting
    if (_isAlphabeticalSort) {
      filtered.sort((a, b) {
        final titleA = a['title'] as String? ?? '';
        final titleB = b['title'] as String? ?? '';
        return titleA.compareTo(titleB);
      });
    } else {
      filtered.sort((a, b) {
        final numberA = a['number'] as int? ?? 0;
        final numberB = b['number'] as int? ?? 0;
        return numberA.compareTo(numberB);
      });
    }

    return filtered;
  }

  void _toggleFavorite(int songId) {
    setState(() {
      if (_favoriteIds.contains(songId)) {
        _favoriteIds.remove(songId);
      } else {
        _favoriteIds.add(songId);
      }
    });

    // Haptic feedback
    HapticFeedback.lightImpact();
  }

  void _toggleSearch() {
    setState(() {
      _isSearchVisible = !_isSearchVisible;
      if (!_isSearchVisible) {
        _searchQuery = '';
      }
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
    });
  }

  void _toggleSort() {
    setState(() {
      _isAlphabeticalSort = !_isAlphabeticalSort;
    });
    HapticFeedback.selectionClick();
  }

  void _navigateToSongDetail(Map<String, dynamic> song) {
    Navigator.pushNamed(
      context,
      '/song-detail-screen',
      arguments: song,
    );
  }

  Future<void> _onRefresh() async {
    // Simulate refresh delay
    await Future.delayed(const Duration(milliseconds: 500));
    setState(() {
      // Refresh recently viewed tracking or reload data
    });
  }

  @override
  Widget build(BuildContext context) {
    final filteredSongs = _filteredSongs;

    return Scaffold(
      backgroundColor: AppTheme.backgroundLight,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryLight,
        foregroundColor: AppTheme.onPrimaryLight,
        elevation: 2,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: CustomIconWidget(
            iconName: 'arrow_back',
            color: AppTheme.onPrimaryLight,
            size: 6.w,
          ),
        ),
        title: Text(
          _categoryName,
          style: AppTheme.lightTheme.textTheme.titleLarge?.copyWith(
            color: AppTheme.onPrimaryLight,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            onPressed: _toggleSearch,
            icon: CustomIconWidget(
              iconName: _isSearchVisible ? 'close' : 'search',
              color: AppTheme.onPrimaryLight,
              size: 6.w,
            ),
          ),
          SizedBox(width: 2.w),
        ],
      ),
      body: Column(
        children: [
          // Search bar (conditionally visible)
          if (_isSearchVisible)
            SearchBarWidget(
              onSearchChanged: _onSearchChanged,
              onClose: _toggleSearch,
            ),

          // Sort header
          SortHeaderWidget(
            isAlphabetical: _isAlphabeticalSort,
            onSortToggle: _toggleSort,
            songCount: filteredSongs.length,
            categoryName: _categoryName,
          ),

          // Songs list
          Expanded(
            child: filteredSongs.isEmpty
                ? EmptyStateWidget(
                    message: _searchQuery.isNotEmpty
                        ? 'Aucun chant trouvé'
                        : 'Aucun chant dans cette catégorie',
                    isSearchResult: _searchQuery.isNotEmpty,
                  )
                : RefreshIndicator(
                    onRefresh: _onRefresh,
                    color: AppTheme.primaryLight,
                    child: ListView.builder(
                      padding: EdgeInsets.symmetric(vertical: 1.h),
                      itemCount: filteredSongs.length,
                      itemBuilder: (context, index) {
                        final song = filteredSongs[index];
                        final songId = song['id'] as int? ?? 0;

                        return SongCardWidget(
                          song: song,
                          isFavorite: _favoriteIds.contains(songId),
                          onFavoriteToggle: () => _toggleFavorite(songId),
                          onTap: () => _navigateToSongDetail(song),
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: _favoriteIds.isNotEmpty
          ? FloatingActionButton(
              onPressed: () =>
                  Navigator.pushNamed(context, '/favorites-screen'),
              backgroundColor: AppTheme.accentLight,
              child: CustomIconWidget(
                iconName: 'favorite',
                color: AppTheme.onPrimaryLight,
                size: 6.w,
              ),
            )
          : null,
    );
  }
}
