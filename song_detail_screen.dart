import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sizer/sizer.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../core/app_export.dart';
import './widgets/favorite_fab_widget.dart';
import './widgets/font_size_controls_widget.dart';
import './widgets/lyrics_display_widget.dart';
import './widgets/night_mode_toggle_widget.dart';

class SongDetailScreen extends StatefulWidget {
  const SongDetailScreen({Key? key}) : super(key: key);

  @override
  State<SongDetailScreen> createState() => _SongDetailScreenState();
}

class _SongDetailScreenState extends State<SongDetailScreen> {
  // Mock song data
  final Map<String, dynamic> songData = {
    "id": 1,
    "title": "Esprit de Dieu, souffle de vie",
    "category": "Louange",
    "lyrics": """Esprit de Dieu, souffle de vie,
Esprit de Dieu, souffle de feu,
Viens nous brûler, viens nous saisir,
Viens nous remplir de ton amour.

Refrain :
Viens Esprit Saint, viens dans nos cœurs,
Viens Esprit Saint, nous t'attendons,
Viens comme un feu, viens comme un vent,
Viens nous donner la vie.

Esprit de Dieu, source de paix,
Esprit de Dieu, force d'en haut,
Viens nous guider, viens nous conduire,
Viens nous montrer le chemin.

(Refrain)

Esprit de Dieu, consolateur,
Esprit de Dieu, notre défenseur,
Viens nous aider, viens nous soutenir,
Viens nous donner l'espoir.

(Refrain)

Esprit de Dieu, lumière du monde,
Esprit de Dieu, vérité pure,
Viens éclairer nos cœurs obscurs,
Viens nous révéler Jésus.

(Refrain)""",
    "author": "Communauté du Renouveau",
    "year": "1985",
  };

  bool _isFavorite = false;
  bool _isNightMode = false;
  double _fontSize = 16.0;
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _loadPreferences();
    _saveToRecentlyViewed();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isFavorite = prefs.getBool('favorite_${songData["id"]}') ?? false;
      _isNightMode = prefs.getBool('night_mode') ?? false;
      _fontSize = prefs.getDouble('font_size') ?? 16.0;
    });
  }

  Future<void> _saveToRecentlyViewed() async {
    final prefs = await SharedPreferences.getInstance();
    List<String> recentSongs = prefs.getStringList('recent_songs') ?? [];

    final songId = songData["id"].toString();
    recentSongs.remove(songId); // Remove if already exists
    recentSongs.insert(0, songId); // Add to beginning

    // Keep only last 20 songs
    if (recentSongs.length > 20) {
      recentSongs = recentSongs.take(20).toList();
    }

    await prefs.setStringList('recent_songs', recentSongs);
    await prefs.setString('recent_song_${songId}_title', songData["title"]);
    await prefs.setString(
        'recent_song_${songId}_category', songData["category"]);
    await prefs.setInt('recent_song_${songId}_timestamp',
        DateTime.now().millisecondsSinceEpoch);
  }

  Future<void> _toggleFavorite() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isFavorite = !_isFavorite;
    });

    await prefs.setBool('favorite_${songData["id"]}', _isFavorite);

    // Update favorites list
    List<String> favorites = prefs.getStringList('favorite_songs') ?? [];
    final songId = songData["id"].toString();

    if (_isFavorite) {
      if (!favorites.contains(songId)) {
        favorites.add(songId);
        await prefs.setString(
            'favorite_song_${songId}_title', songData["title"]);
        await prefs.setString(
            'favorite_song_${songId}_category', songData["category"]);
        await prefs.setString(
            'favorite_song_${songId}_lyrics', songData["lyrics"]);
      }
    } else {
      favorites.remove(songId);
    }

    await prefs.setStringList('favorite_songs', favorites);
  }

  Future<void> _toggleNightMode() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _isNightMode = !_isNightMode;
    });
    await prefs.setBool('night_mode', _isNightMode);
  }

  Future<void> _increaseFontSize() async {
    if (_fontSize < 24) {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _fontSize += 2;
      });
      await prefs.setDouble('font_size', _fontSize);
    }
  }

  Future<void> _decreaseFontSize() async {
    if (_fontSize > 12) {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        _fontSize -= 2;
      });
      await prefs.setDouble('font_size', _fontSize);
    }
  }

  void _handleDoubleTap() {
    // Simple zoom effect by increasing font size temporarily
    HapticFeedback.mediumImpact();
    _increaseFontSize();
  }

  void _shareText(String text) {
    final shareText =
        '${songData["title"]}\n\n$text\n\n- ${songData["author"]} (${songData["year"]})';

    // Copy to clipboard as sharing functionality
    Clipboard.setData(ClipboardData(text: shareText));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Texte copié pour partage'),
        backgroundColor: _isNightMode
            ? AppTheme.darkTheme.colorScheme.primary
            : AppTheme.lightTheme.colorScheme.primary,
      ),
    );
  }

  void _shareFullSong() {
    final shareText = '''${songData["title"]}
Catégorie: ${songData["category"]}

${songData["lyrics"]}

- ${songData["author"]} (${songData["year"]})

Partagé depuis Renouveau Chants''';

    Clipboard.setData(ClipboardData(text: shareText));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Chant copié pour partage'),
        backgroundColor: _isNightMode
            ? AppTheme.darkTheme.colorScheme.primary
            : AppTheme.lightTheme.colorScheme.primary,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: _isNightMode ? AppTheme.darkTheme : AppTheme.lightTheme,
      child: Scaffold(
        backgroundColor:
            _isNightMode ? AppTheme.backgroundDark : AppTheme.backgroundLight,
        appBar: AppBar(
          backgroundColor: _isNightMode
              ? AppTheme.darkTheme.colorScheme.surface
              : AppTheme.lightTheme.colorScheme.primary,
          foregroundColor: _isNightMode
              ? AppTheme.darkTheme.colorScheme.onSurface
              : AppTheme.lightTheme.colorScheme.onPrimary,
          elevation: 1,
          leading: IconButton(
            onPressed: () => Navigator.pop(context),
            icon: CustomIconWidget(
              iconName: 'arrow_back',
              color: _isNightMode
                  ? AppTheme.darkTheme.colorScheme.onSurface
                  : AppTheme.lightTheme.colorScheme.onPrimary,
              size: 24,
            ),
          ),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                songData["title"],
                style: GoogleFonts.crimsonText(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.w600,
                  color: _isNightMode
                      ? AppTheme.darkTheme.colorScheme.onSurface
                      : AppTheme.lightTheme.colorScheme.onPrimary,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                songData["category"],
                style: GoogleFonts.inter(
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w400,
                  color: (_isNightMode
                          ? AppTheme.darkTheme.colorScheme.onSurface
                          : AppTheme.lightTheme.colorScheme.onPrimary)
                      .withValues(alpha: 0.8),
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: _shareFullSong,
              icon: CustomIconWidget(
                iconName: 'share',
                color: _isNightMode
                    ? AppTheme.darkTheme.colorScheme.onSurface
                    : AppTheme.lightTheme.colorScheme.onPrimary,
                size: 24,
              ),
            ),
          ],
        ),
        body: Stack(
          children: [
            // Main content
            SingleChildScrollView(
              controller: _scrollController,
              physics: BouncingScrollPhysics(),
              child: Column(
                children: [
                  // Song info header
                  Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(4.w),
                    decoration: BoxDecoration(
                      color: _isNightMode
                          ? AppTheme.darkTheme.colorScheme.surface
                          : AppTheme.lightTheme.colorScheme.surface,
                      boxShadow: [
                        BoxShadow(
                          color: _isNightMode
                              ? AppTheme.shadowDark
                              : AppTheme.shadowLight,
                          blurRadius: 4,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Auteur: ${songData["author"]}',
                                    style: GoogleFonts.inter(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w500,
                                      color: _isNightMode
                                          ? AppTheme.textSecondaryDark
                                          : AppTheme.textSecondaryLight,
                                    ),
                                  ),
                                  SizedBox(height: 0.5.h),
                                  Text(
                                    'Année: ${songData["year"]}',
                                    style: GoogleFonts.inter(
                                      fontSize: 12.sp,
                                      fontWeight: FontWeight.w500,
                                      color: _isNightMode
                                          ? AppTheme.textSecondaryDark
                                          : AppTheme.textSecondaryLight,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                  horizontal: 3.w, vertical: 1.h),
                              decoration: BoxDecoration(
                                color: (_isNightMode
                                        ? AppTheme.darkTheme.colorScheme.primary
                                        : AppTheme
                                            .lightTheme.colorScheme.primary)
                                    .withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: _isNightMode
                                      ? AppTheme.darkTheme.colorScheme.primary
                                      : AppTheme.lightTheme.colorScheme.primary,
                                  width: 1,
                                ),
                              ),
                              child: Text(
                                songData["category"],
                                style: GoogleFonts.inter(
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.w600,
                                  color: _isNightMode
                                      ? AppTheme.darkTheme.colorScheme.primary
                                      : AppTheme.lightTheme.colorScheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Lyrics display
                  LyricsDisplayWidget(
                    lyrics: songData["lyrics"],
                    fontSize: _fontSize,
                    isNightMode: _isNightMode,
                    onDoubleTap: _handleDoubleTap,
                    onTextSelected: _shareText,
                  ),

                  // Bottom padding for FAB
                  SizedBox(height: 12.h),
                ],
              ),
            ),

            // Bottom toolbar
            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: EdgeInsets.all(4.w),
                decoration: BoxDecoration(
                  color: (_isNightMode
                          ? AppTheme.darkTheme.colorScheme.surface
                          : AppTheme.lightTheme.colorScheme.surface)
                      .withValues(alpha: 0.95),
                  boxShadow: [
                    BoxShadow(
                      color: _isNightMode
                          ? AppTheme.shadowDark
                          : AppTheme.shadowLight,
                      blurRadius: 8,
                      offset: Offset(0, -2),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      FontSizeControlsWidget(
                        currentFontSize: _fontSize,
                        onDecrease: _decreaseFontSize,
                        onIncrease: _increaseFontSize,
                        isNightMode: _isNightMode,
                      ),
                      NightModeToggleWidget(
                        isNightMode: _isNightMode,
                        onToggle: (value) => _toggleNightMode(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
        floatingActionButton: Padding(
          padding: EdgeInsets.only(bottom: 10.h),
          child: FavoriteFabWidget(
            isFavorite: _isFavorite,
            onToggle: _toggleFavorite,
            isNightMode: _isNightMode,
          ),
        ),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      ),
    );
  }
}