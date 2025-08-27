import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';
import '../../models/song_model.dart';
import '../../models/category_model.dart';
import '../../services/admin_service.dart';

class SongFormScreen extends StatefulWidget {
  final Song? song;

  const SongFormScreen({super.key, this.song});

  @override
  State<SongFormScreen> createState() => _SongFormScreenState();
}

class _SongFormScreenState extends State<SongFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _lyricsController = TextEditingController();
  final _authorController = TextEditingController();
  final _composerController = TextEditingController();
  final _yearController = TextEditingController();
  final _copyrightController = TextEditingController();
  final _songNumberController = TextEditingController();
  final _tagsController = TextEditingController();
  final _audioUrlController = TextEditingController();
  final _sheetMusicUrlController = TextEditingController();
  final _youtubeUrlController = TextEditingController();
  final _spotifyUrlController = TextEditingController();

  List<Category> _categories = [];
  String? _selectedCategoryId;
  String _selectedStatus = 'draft';
  bool _isFeatured = false;
  bool _isLoading = false;
  bool _isLoadingCategories = true;

  @override
  void initState() {
    super.initState();
    _loadCategories();
    _initializeForm();
  }

  Future<void> _loadCategories() async {
    try {
      final categories = await AdminService.getAllCategories();
      setState(() {
        _categories = categories;
        _isLoadingCategories = false;
      });
    } catch (error) {
      setState(() {
        _isLoadingCategories = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Erreur de chargement des catégories: $error')),
        );
      }
    }
  }

  void _initializeForm() {
    if (widget.song != null) {
      final song = widget.song!;
      _titleController.text = song.title;
      _lyricsController.text = song.lyrics;
      _authorController.text = song.author ?? '';
      _composerController.text = song.composer ?? '';
      _yearController.text = song.yearComposed?.toString() ?? '';
      _copyrightController.text = song.copyrightInfo ?? '';
      _songNumberController.text = song.songNumber?.toString() ?? '';
      _tagsController.text = song.tags.join(', ');
      _audioUrlController.text = song.audioFileUrl ?? '';
      _sheetMusicUrlController.text = song.sheetMusicUrl ?? '';
      _youtubeUrlController.text = song.youtubeUrl ?? '';
      _spotifyUrlController.text = song.spotifyUrl ?? '';

      _selectedCategoryId = song.categoryId;
      _selectedStatus = song.status;
      _isFeatured = song.isFeatured;
    }
  }

  Future<void> _saveSong() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    try {
      final songData = {
        'title': _titleController.text.trim(),
        'lyrics': _lyricsController.text.trim(),
        'author': _authorController.text.trim().isEmpty
            ? null
            : _authorController.text.trim(),
        'composer': _composerController.text.trim().isEmpty
            ? null
            : _composerController.text.trim(),
        'year_composed': _yearController.text.trim().isEmpty
            ? null
            : int.tryParse(_yearController.text.trim()),
        'copyright_info': _copyrightController.text.trim().isEmpty
            ? null
            : _copyrightController.text.trim(),
        'song_number': _songNumberController.text.trim().isEmpty
            ? null
            : int.tryParse(_songNumberController.text.trim()),
        'category_id': _selectedCategoryId,
        'status': _selectedStatus,
        'tags': _tagsController.text.trim().isEmpty
            ? <String>[]
            : _tagsController.text
                .split(',')
                .map((tag) => tag.trim())
                .where((tag) => tag.isNotEmpty)
                .toList(),
        'audio_file_url': _audioUrlController.text.trim().isEmpty
            ? null
            : _audioUrlController.text.trim(),
        'sheet_music_url': _sheetMusicUrlController.text.trim().isEmpty
            ? null
            : _sheetMusicUrlController.text.trim(),
        'youtube_url': _youtubeUrlController.text.trim().isEmpty
            ? null
            : _youtubeUrlController.text.trim(),
        'spotify_url': _spotifyUrlController.text.trim().isEmpty
            ? null
            : _spotifyUrlController.text.trim(),
        'is_featured': _isFeatured,
      };

      if (widget.song != null) {
        // Update existing song
        await AdminService.updateSong(widget.song!.id, songData);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Chant mis à jour avec succès')),
          );
        }
      } else {
        // Create new song
        await AdminService.createSong(songData);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Chant créé avec succès')),
          );
        }
      }

      if (mounted) {
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $error')),
        );
      }
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _deleteSong() async {
    if (widget.song == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Supprimer le chant',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        content: Text(
            'Êtes-vous sûr de vouloir supprimer "${widget.song!.title}" ?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Annuler'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Supprimer'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await AdminService.deleteSong(widget.song!.id);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Chant supprimé avec succès')),
          );
          Navigator.of(context).pop();
        }
      } catch (error) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Erreur: $error')),
          );
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.song != null ? 'Modifier le chant' : 'Nouveau chant',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
        actions: [
          if (widget.song != null)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: _deleteSong,
            ),
        ],
      ),
      body: _isLoadingCategories
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: SingleChildScrollView(
                padding: EdgeInsets.all(4.w),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Basic Information
                    Text(
                      'Informations de base',
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),

                    // Title
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: 'Titre *',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Le titre est requis';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 2.h),

                    // Lyrics
                    TextFormField(
                      controller: _lyricsController,
                      decoration: InputDecoration(
                        labelText: 'Paroles *',
                        alignLabelWithHint: true,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      maxLines: 8,
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Les paroles sont requises';
                        }
                        return null;
                      },
                    ),
                    SizedBox(height: 2.h),

                    // Author and Composer
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _authorController,
                            decoration: InputDecoration(
                              labelText: 'Auteur',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: TextFormField(
                            controller: _composerController,
                            decoration: InputDecoration(
                              labelText: 'Compositeur',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 3.h),

                    // Category and Status
                    Text(
                      'Classification',
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),

                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedCategoryId,
                            decoration: InputDecoration(
                              labelText: 'Catégorie',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            items: [
                              const DropdownMenuItem(
                                value: null,
                                child: Text('Aucune catégorie'),
                              ),
                              ..._categories.map((category) => DropdownMenuItem(
                                    value: category.id,
                                    child: Text(category.name),
                                  )),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedCategoryId = value;
                              });
                            },
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: _selectedStatus,
                            decoration: InputDecoration(
                              labelText: 'Statut',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            items: const [
                              DropdownMenuItem(
                                  value: 'draft', child: Text('Brouillon')),
                              DropdownMenuItem(
                                  value: 'published', child: Text('Publié')),
                              DropdownMenuItem(
                                  value: 'archived', child: Text('Archivé')),
                            ],
                            onChanged: (value) {
                              setState(() {
                                _selectedStatus = value!;
                              });
                            },
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),

                    // Tags
                    TextFormField(
                      controller: _tagsController,
                      decoration: InputDecoration(
                        labelText: 'Mots-clés (séparés par des virgules)',
                        hintText: 'louange, adoration, noël',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(height: 3.h),

                    // Additional Information
                    Text(
                      'Informations complémentaires',
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),

                    // Year and Song Number
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _yearController,
                            decoration: InputDecoration(
                              labelText: 'Année de composition',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                        SizedBox(width: 4.w),
                        Expanded(
                          child: TextFormField(
                            controller: _songNumberController,
                            decoration: InputDecoration(
                              labelText: 'Numéro du chant',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            keyboardType: TextInputType.number,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 2.h),

                    // Copyright
                    TextFormField(
                      controller: _copyrightController,
                      decoration: InputDecoration(
                        labelText: 'Droits d\'auteur',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(height: 3.h),

                    // Media URLs
                    Text(
                      'Médias et liens',
                      style: GoogleFonts.inter(
                        fontSize: 16.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    SizedBox(height: 2.h),

                    // Audio URL
                    TextFormField(
                      controller: _audioUrlController,
                      decoration: InputDecoration(
                        labelText: 'URL du fichier audio',
                        prefixIcon: const Icon(Icons.audiotrack),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(height: 2.h),

                    // Sheet Music URL
                    TextFormField(
                      controller: _sheetMusicUrlController,
                      decoration: InputDecoration(
                        labelText: 'URL de la partition',
                        prefixIcon: const Icon(Icons.music_note),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(height: 2.h),

                    // YouTube URL
                    TextFormField(
                      controller: _youtubeUrlController,
                      decoration: InputDecoration(
                        labelText: 'URL YouTube',
                        prefixIcon: const Icon(Icons.video_library),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(height: 2.h),

                    // Spotify URL
                    TextFormField(
                      controller: _spotifyUrlController,
                      decoration: InputDecoration(
                        labelText: 'URL Spotify',
                        prefixIcon: const Icon(Icons.music_video),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                    ),
                    SizedBox(height: 2.h),

                    // Featured toggle
                    SwitchListTile(
                      title: Text(
                        'Chant mis en avant',
                        style: GoogleFonts.inter(fontWeight: FontWeight.w500),
                      ),
                      subtitle:
                          const Text('Afficher ce chant dans les suggestions'),
                      value: _isFeatured,
                      onChanged: (value) {
                        setState(() {
                          _isFeatured = value;
                        });
                      },
                    ),

                    SizedBox(height: 4.h),
                  ],
                ),
              ),
            ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(4.w),
          child: ElevatedButton(
            onPressed: _isLoading ? null : _saveSong,
            style: ElevatedButton.styleFrom(
              padding: EdgeInsets.symmetric(vertical: 2.h),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: _isLoading
                ? const CircularProgressIndicator()
                : Text(
                    widget.song != null ? 'Mettre à jour' : 'Créer le chant',
                    style: GoogleFonts.inter(
                      fontSize: 14.sp,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _titleController.dispose();
    _lyricsController.dispose();
    _authorController.dispose();
    _composerController.dispose();
    _yearController.dispose();
    _copyrightController.dispose();
    _songNumberController.dispose();
    _tagsController.dispose();
    _audioUrlController.dispose();
    _sheetMusicUrlController.dispose();
    _youtubeUrlController.dispose();
    _spotifyUrlController.dispose();
    super.dispose();
  }
}
