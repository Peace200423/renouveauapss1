import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/category_model.dart';
import '../models/song_model.dart';
import './supabase_service.dart';

class AdminService {
  static final SupabaseClient _client = SupabaseService.instance;

  // Songs CRUD Operations
  static Future<List<Song>> getAllSongs({
    String? status,
    String? categoryId,
    String? searchQuery,
    int limit = 50,
    int offset = 0,
  }) async {
    try {
      var query = _client.from('songs').select('''
        *, 
        categories(id, name, color_code)
      ''');

      // Apply filters
      if (status != null && status != 'all') {
        query = query.eq('status', status);
      }
      if (categoryId != null && categoryId.isNotEmpty) {
        query = query.eq('category_id', categoryId);
      }
      if (searchQuery != null && searchQuery.isNotEmpty) {
        query = query.or(
            'title.ilike.%$searchQuery%,lyrics.ilike.%$searchQuery%,author.ilike.%$searchQuery%');
      }

      final response = await query
          .order('created_at', ascending: false)
          .range(offset, offset + limit - 1);

      return response.map<Song>((data) => Song.fromMap(data)).toList();
    } catch (error) {
      throw Exception('Failed to fetch songs: $error');
    }
  }

  static Future<Song> createSong(Map<String, dynamic> songData) async {
    try {
      final currentUser = SupabaseService.currentUser;
      if (currentUser == null) throw Exception('User not authenticated');

      songData['created_by'] = currentUser.id;
      songData['created_at'] = DateTime.now().toIso8601String();
      songData['updated_at'] = DateTime.now().toIso8601String();

      final response =
          await _client.from('songs').insert(songData).select().single();

      return Song.fromMap(response);
    } catch (error) {
      throw Exception('Failed to create song: $error');
    }
  }

  static Future<Song> updateSong(
      String id, Map<String, dynamic> updates) async {
    try {
      updates['updated_at'] = DateTime.now().toIso8601String();

      final response = await _client
          .from('songs')
          .update(updates)
          .eq('id', id)
          .select()
          .single();

      return Song.fromMap(response);
    } catch (error) {
      throw Exception('Failed to update song: $error');
    }
  }

  static Future<void> deleteSong(String id) async {
    try {
      await _client.from('songs').delete().eq('id', id);
    } catch (error) {
      throw Exception('Failed to delete song: $error');
    }
  }

  static Future<void> bulkDeleteSongs(List<String> songIds) async {
    try {
      await _client.from('songs').delete().inFilter('id', songIds);
    } catch (error) {
      throw Exception('Failed to bulk delete songs: $error');
    }
  }

  static Future<void> bulkUpdateSongsStatus(
      List<String> songIds, String status) async {
    try {
      await _client.from('songs').update({
        'status': status,
        'updated_at': DateTime.now().toIso8601String(),
      }).inFilter('id', songIds);
    } catch (error) {
      throw Exception('Failed to bulk update songs: $error');
    }
  }

  // Categories CRUD Operations
  static Future<List<Category>> getAllCategories() async {
    try {
      final response = await _client
          .from('categories')
          .select()
          .order('is_system_category', ascending: false)
          .order('name', ascending: true);

      return response.map<Category>((data) => Category.fromMap(data)).toList();
    } catch (error) {
      throw Exception('Failed to fetch categories: $error');
    }
  }

  static Future<Category> createCategory(
      Map<String, dynamic> categoryData) async {
    try {
      final currentUser = SupabaseService.currentUser;
      if (currentUser == null) throw Exception('User not authenticated');

      categoryData['created_by'] = currentUser.id;
      categoryData['created_at'] = DateTime.now().toIso8601String();
      categoryData['updated_at'] = DateTime.now().toIso8601String();

      final response = await _client
          .from('categories')
          .insert(categoryData)
          .select()
          .single();

      return Category.fromMap(response);
    } catch (error) {
      throw Exception('Failed to create category: $error');
    }
  }

  static Future<Category> updateCategory(
      String id, Map<String, dynamic> updates) async {
    try {
      updates['updated_at'] = DateTime.now().toIso8601String();

      final response = await _client
          .from('categories')
          .update(updates)
          .eq('id', id)
          .select()
          .single();

      return Category.fromMap(response);
    } catch (error) {
      throw Exception('Failed to update category: $error');
    }
  }

  static Future<void> deleteCategory(String id) async {
    try {
      await _client.from('categories').delete().eq('id', id);
    } catch (error) {
      throw Exception('Failed to delete category: $error');
    }
  }

  // Statistics
  static Future<Map<String, dynamic>> getAdminStatistics() async {
    try {
      final songsResponse = await _client.from('songs').select().count();
      final publishedSongsResponse = await _client
          .from('songs')
          .select()
          .eq('status', 'published')
          .count();
      final categoriesResponse =
          await _client.from('categories').select().count();
      final usersResponse =
          await _client.from('user_profiles').select().count();

      return {
        'total_songs': songsResponse.count ?? 0,
        'published_songs': publishedSongsResponse.count ?? 0,
        'total_categories': categoriesResponse.count ?? 0,
        'total_users': usersResponse.count ?? 0,
      };
    } catch (error) {
      throw Exception('Failed to fetch statistics: $error');
    }
  }

  // Search and filtering
  static Future<List<Song>> searchSongs({
    required String query,
    String? categoryId,
    List<String>? tags,
    int limit = 20,
  }) async {
    try {
      var searchQuery = _client.from('songs').select('''
        *, 
        categories(id, name, color_code)
      ''');

      if (query.isNotEmpty) {
        searchQuery = searchQuery.or(
            'title.ilike.%$query%,lyrics.ilike.%$query%,author.ilike.%$query%');
      }

      if (categoryId != null && categoryId.isNotEmpty) {
        searchQuery = searchQuery.eq('category_id', categoryId);
      }

      if (tags != null && tags.isNotEmpty) {
        searchQuery = searchQuery.overlaps('tags', tags);
      }

      final response = await searchQuery
          .eq('status', 'published')
          .order('favorite_count', ascending: false)
          .limit(limit);

      return response.map<Song>((data) => Song.fromMap(data)).toList();
    } catch (error) {
      throw Exception('Failed to search songs: $error');
    }
  }
}
