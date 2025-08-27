import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:sizer/sizer.dart';
import '../../models/song_model.dart';
import '../../models/category_model.dart';
import '../../services/admin_service.dart';
import '../song_form_screen/song_form_screen.dart';

class AdminSongsScreen extends StatefulWidget {
  final String? initialStatus;

  const AdminSongsScreen({super.key, this.initialStatus});

  @override
  State<AdminSongsScreen> createState() => _AdminSongsScreenState();
}

class _AdminSongsScreenState extends State<AdminSongsScreen> {
  List<Song> _songs = [];
  List<Category> _categories = [];
  bool _isLoading = true;
  String? _error;

  // Filters
  String _selectedStatus = 'all';
  String _selectedCategoryId = '';
  String _searchQuery = '';

  // Selection
  Set<String> _selectedSongs = {};
  bool _isSelectionMode = false;

  @override
  void initState() {
    super.initState();
    _selectedStatus = widget.initialStatus ?? 'all';
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      setState(() {
        _isLoading = true;
        _error = null;
      });

      final results = await Future.wait([
        AdminService.getAllSongs(
          status: _selectedStatus == 'all' ? null : _selectedStatus,
          categoryId: _selectedCategoryId.isEmpty ? null : _selectedCategoryId,
          searchQuery: _searchQuery.isEmpty ? null : _searchQuery,
        ),
        AdminService.getAllCategories(),
      ]);

      setState(() {
        _songs = results[0] as List<Song>;
        _categories = results[1] as List<Category>;
        _isLoading = false;
      });
    } catch (error) {
      setState(() {
        _error = error.toString();
        _isLoading = false;
      });
    }
  }

  void _onSearch(String query) {
    setState(() {
      _searchQuery = query;
    });
    _loadData();
  }

  void _onFilterChange() {
    _loadData();
  }

  void _toggleSelection(String songId) {
    setState(() {
      if (_selectedSongs.contains(songId)) {
        _selectedSongs.remove(songId);
      } else {
        _selectedSongs.add(songId);
      }
      _isSelectionMode = _selectedSongs.isNotEmpty;
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedSongs.clear();
      _isSelectionMode = false;
    });
  }

  Future<void> _bulkDelete() async {
    if (_selectedSongs.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          'Supprimer les chants',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        content: Text(
            'Êtes-vous sûr de vouloir supprimer ${_selectedSongs.length} chant(s) ?'),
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
        await AdminService.bulkDeleteSongs(_selectedSongs.toList());
        _clearSelection();
        _loadData();
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Chants supprimés avec succès')),
          );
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

  Future<void> _bulkUpdateStatus(String status) async {
    if (_selectedSongs.isEmpty) return;

    try {
      await AdminService.bulkUpdateSongsStatus(_selectedSongs.toList(), status);
      _clearSelection();
      _loadData();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Statut mis à jour: $status')),
        );
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Erreur: $error')),
        );
      }
    }
  }

  Widget _buildSongCard(Song song) {
    final isSelected = _selectedSongs.contains(song.id);
    final category = _categories.firstWhere(
      (cat) => cat.id == song.categoryId,
      orElse: () => Category(
        id: '',
        name: 'Sans catégorie',
        categoryType: 'theme',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );

    return Card(
      margin: EdgeInsets.only(bottom: 2.h),
      child: InkWell(
        onTap: () {
          if (_isSelectionMode) {
            _toggleSelection(song.id);
          } else {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => SongFormScreen(song: song),
              ),
            ).then((_) => _loadData());
          }
        },
        onLongPress: () => _toggleSelection(song.id),
        child: Container(
          padding: EdgeInsets.all(4.w),
          decoration: BoxDecoration(
            border: isSelected
                ? Border.all(color: Theme.of(context).primaryColor, width: 2)
                : null,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (_isSelectionMode)
                    Checkbox(
                      value: isSelected,
                      onChanged: (_) => _toggleSelection(song.id),
                    ),
                  Expanded(
                    child: Text(
                      song.title,
                      style: GoogleFonts.inter(
                        fontSize: 14.sp,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                    decoration: BoxDecoration(
                      color: _getStatusColor(song.status),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _getStatusText(song.status),
                      style: GoogleFonts.inter(
                        fontSize: 10.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],
              ),
              if (song.author != null) ...[
                SizedBox(height: 1.h),
                Text(
                  'Par: ${song.author}',
                  style: GoogleFonts.inter(
                    fontSize: 12.sp,
                    color: Colors.grey[600],
                  ),
                ),
              ],
              SizedBox(height: 1.h),
              Row(
                children: [
                  Container(
                    padding:
                        EdgeInsets.symmetric(horizontal: 2.w, vertical: 0.5.h),
                    decoration: BoxDecoration(
                      color: Color(int.parse(
                          category.colorCode.replaceFirst('#', '0xFF'))),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      category.name,
                      style: GoogleFonts.inter(
                        fontSize: 10.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Row(
                    children: [
                      Icon(Icons.favorite, size: 4.w, color: Colors.grey[400]),
                      SizedBox(width: 1.w),
                      Text(
                        song.favoriteCount.toString(),
                        style: GoogleFonts.inter(
                            fontSize: 10.sp, color: Colors.grey[600]),
                      ),
                      SizedBox(width: 3.w),
                      Icon(Icons.visibility,
                          size: 4.w, color: Colors.grey[400]),
                      SizedBox(width: 1.w),
                      Text(
                        song.viewCount.toString(),
                        style: GoogleFonts.inter(
                            fontSize: 10.sp, color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
              if (song.tags.isNotEmpty) ...[
                SizedBox(height: 1.h),
                Wrap(
                  spacing: 1.w,
                  children: song.tags
                      .take(3)
                      .map((tag) => Chip(
                            label: Text(
                              tag,
                              style: GoogleFonts.inter(fontSize: 10.sp),
                            ),
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                            visualDensity: VisualDensity.compact,
                          ))
                      .toList(),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status) {
      case 'published':
        return Colors.green;
      case 'draft':
        return Colors.orange;
      case 'archived':
        return Colors.grey;
      default:
        return Colors.grey;
    }
  }

  String _getStatusText(String status) {
    switch (status) {
      case 'published':
        return 'Publié';
      case 'draft':
        return 'Brouillon';
      case 'archived':
        return 'Archivé';
      default:
        return status;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _isSelectionMode
              ? '${_selectedSongs.length} sélectionné(s)'
              : 'Gestion des chants',
          style: GoogleFonts.inter(fontWeight: FontWeight.w600),
        ),
        elevation: 0,
        leading: _isSelectionMode
            ? IconButton(
                icon: const Icon(Icons.close),
                onPressed: _clearSelection,
              )
            : null,
        actions: _isSelectionMode
            ? [
                PopupMenuButton<String>(
                  onSelected: (value) {
                    switch (value) {
                      case 'delete':
                        _bulkDelete();
                        break;
                      case 'publish':
                        _bulkUpdateStatus('published');
                        break;
                      case 'draft':
                        _bulkUpdateStatus('draft');
                        break;
                      case 'archive':
                        _bulkUpdateStatus('archived');
                        break;
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'publish',
                      child: Row(
                        children: [
                          Icon(Icons.publish, color: Colors.green),
                          SizedBox(width: 8),
                          Text('Publier'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'draft',
                      child: Row(
                        children: [
                          Icon(Icons.edit, color: Colors.orange),
                          SizedBox(width: 8),
                          Text('Mettre en brouillon'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'archive',
                      child: Row(
                        children: [
                          Icon(Icons.archive, color: Colors.grey),
                          SizedBox(width: 8),
                          Text('Archiver'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Supprimer'),
                        ],
                      ),
                    ),
                  ],
                ),
              ]
            : [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  onPressed: _loadData,
                ),
              ],
      ),
      body: Column(
        children: [
          // Search and filters
          Container(
            padding: EdgeInsets.all(4.w),
            child: Column(
              children: [
                // Search bar
                TextField(
                  onChanged: _onSearch,
                  decoration: InputDecoration(
                    hintText: 'Rechercher des chants...',
                    prefixIcon: const Icon(Icons.search),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
                SizedBox(height: 2.h),

                // Filters
                Row(
                  children: [
                    // Status filter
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
                          DropdownMenuItem(value: 'all', child: Text('Tous')),
                          DropdownMenuItem(
                              value: 'published', child: Text('Publié')),
                          DropdownMenuItem(
                              value: 'draft', child: Text('Brouillon')),
                          DropdownMenuItem(
                              value: 'archived', child: Text('Archivé')),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedStatus = value!;
                          });
                          _onFilterChange();
                        },
                      ),
                    ),

                    SizedBox(width: 4.w),

                    // Category filter
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: _selectedCategoryId.isEmpty
                            ? null
                            : _selectedCategoryId,
                        decoration: InputDecoration(
                          labelText: 'Catégorie',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        items: [
                          const DropdownMenuItem(
                              value: '', child: Text('Toutes')),
                          ..._categories.map((category) => DropdownMenuItem(
                                value: category.id,
                                child: Text(category.name),
                              )),
                        ],
                        onChanged: (value) {
                          setState(() {
                            _selectedCategoryId = value ?? '';
                          });
                          _onFilterChange();
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Songs list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.error_outline,
                              size: 15.w,
                              color: Colors.red,
                            ),
                            SizedBox(height: 2.h),
                            Text(
                              'Erreur de chargement',
                              style: GoogleFonts.inter(
                                fontSize: 16.sp,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            SizedBox(height: 1.h),
                            ElevatedButton(
                              onPressed: _loadData,
                              child: const Text('Réessayer'),
                            ),
                          ],
                        ),
                      )
                    : _songs.isEmpty
                        ? Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.library_music_outlined,
                                  size: 15.w,
                                  color: Colors.grey[400],
                                ),
                                SizedBox(height: 2.h),
                                Text(
                                  'Aucun chant trouvé',
                                  style: GoogleFonts.inter(
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                SizedBox(height: 1.h),
                                Text(
                                  'Essayez de modifier vos filtres de recherche',
                                  style: GoogleFonts.inter(
                                    fontSize: 12.sp,
                                    color: Colors.grey[600],
                                  ),
                                ),
                              ],
                            ),
                          )
                        : ListView.builder(
                            padding: EdgeInsets.all(4.w),
                            itemCount: _songs.length,
                            itemBuilder: (context, index) =>
                                _buildSongCard(_songs[index]),
                          ),
          ),
        ],
      ),
      floatingActionButton: _isSelectionMode
          ? null
          : FloatingActionButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const SongFormScreen(),
                  ),
                ).then((_) => _loadData());
              },
              child: const Icon(Icons.add),
            ),
    );
  }
}
