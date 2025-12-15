// lib/services/recent_songs_service.dart
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class RecentSongsService {
  static const String _recentSongsKey = 'recent_songs';
  static const int _maxRecentSongs = 50;

  // Add song to recent
  Future<void> addToRecent(String songId) async {
    final prefs = await SharedPreferences.getInstance();
    List<String> recentSongs = await getRecentSongs();
    
    // Remove if already exists
    recentSongs.remove(songId);
    
    // Add to beginning
    recentSongs.insert(0, songId);
    
    // Keep only max items
    if (recentSongs.length > _maxRecentSongs) {
      recentSongs = recentSongs.sublist(0, _maxRecentSongs);
    }
    
    await prefs.setString(_recentSongsKey, json.encode(recentSongs));
  }

  // Get recent songs
  Future<List<String>> getRecentSongs() async {
    final prefs = await SharedPreferences.getInstance();
    final recentString = prefs.getString(_recentSongsKey);
    
    if (recentString != null) {
      final List<dynamic> decoded = json.decode(recentString);
      return decoded.cast<String>();
    }
    
    return [];
  }

  // Clear recent songs
  Future<void> clearRecent() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_recentSongsKey);
  }
}