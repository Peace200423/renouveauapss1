import 'package:flutter/material.dart';
import '../presentation/category_browse_screen/category_browse_screen.dart';
import '../presentation/splash_screen/splash_screen.dart';
import '../presentation/search_screen/search_screen.dart';
import '../presentation/song_list_screen/song_list_screen.dart';
import '../presentation/favorites_screen/favorites_screen.dart';
import '../presentation/song_detail_screen/song_detail_screen.dart';
import '../presentation/admin_dashboard_screen/admin_dashboard_screen.dart';
import '../presentation/admin_songs_screen/admin_songs_screen.dart';
import '../presentation/admin_categories_screen/admin_categories_screen.dart';
import '../presentation/auth_screen/auth_screen.dart';

class AppRoutes {
  // TODO: Add your routes here
  static const String initial = '/';
  static const String categoryBrowse = '/category-browse-screen';
  static const String splash = '/splash-screen';
  static const String search = '/search-screen';
  static const String songList = '/song-list-screen';
  static const String favorites = '/favorites-screen';
  static const String songDetail = '/song-detail-screen';
  static const String adminDashboard = '/admin-dashboard';
  static const String adminSongs = '/admin-songs';
  static const String adminCategories = '/admin-categories';
  static const String auth = '/auth';

  static Map<String, WidgetBuilder> routes = {
    initial: (context) => const SplashScreen(),
    categoryBrowse: (context) => const CategoryBrowseScreen(),
    splash: (context) => const SplashScreen(),
    search: (context) => const SearchScreen(),
    songList: (context) => const SongListScreen(),
    favorites: (context) => const FavoritesScreen(),
    songDetail: (context) => const SongDetailScreen(),
    adminDashboard: (context) => const AdminDashboardScreen(),
    adminSongs: (context) => const AdminSongsScreen(),
    adminCategories: (context) => const AdminCategoriesScreen(),
    auth: (context) => const AuthScreen(),
    // TODO: Add your other routes here
  };
}
