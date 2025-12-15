// lib/providers/playlist_provider.dart
import 'package:flutter/material.dart';
import '../models/playlist_model.dart';
import '../models/song_model.dart';
import '../services/storage_service.dart';

class PlaylistProvider extends ChangeNotifier {
  final StorageService _storageService;
  List<PlaylistModel> _playlists = [];
  List<SongModel> _allSongs = [];

  PlaylistProvider(this._storageService) {
    _loadPlaylists();
  }

  List<PlaylistModel> get playlists => _playlists;
  List<SongModel> get allSongs => _allSongs;

  // Load playlists from storage
  Future<void> _loadPlaylists() async {
    _playlists = await _storageService.getPlaylists();
    notifyListeners();
  }

  // Set all songs
  void setAllSongs(List<SongModel> songs) {
    _allSongs = songs;
    notifyListeners();
  }

  // Create new playlist
  Future<void> createPlaylist(String name) async {
    final newPlaylist = PlaylistModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      name: name,
      songIds: [],
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    _playlists.add(newPlaylist);
    await _storageService.savePlaylists(_playlists);
    notifyListeners();
  }

  // Delete playlist
  Future<void> deletePlaylist(String playlistId) async {
    _playlists.removeWhere((p) => p.id == playlistId);
    await _storageService.savePlaylists(_playlists);
    notifyListeners();
  }

  // Add song to playlist
  Future<void> addSongToPlaylist(String playlistId, String songId) async {
    final playlistIndex = _playlists.indexWhere((p) => p.id == playlistId);
    if (playlistIndex != -1) {
      if (!_playlists[playlistIndex].songIds.contains(songId)) {
        final updatedSongIds = List<String>.from(_playlists[playlistIndex].songIds)
          ..add(songId);
        _playlists[playlistIndex] = _playlists[playlistIndex].copyWith(
          songIds: updatedSongIds,
          updatedAt: DateTime.now(),
        );
        await _storageService.savePlaylists(_playlists);
        notifyListeners();
      }
    }
  }

  // Remove song from playlist
  Future<void> removeSongFromPlaylist(String playlistId, String songId) async {
    final playlistIndex = _playlists.indexWhere((p) => p.id == playlistId);
    if (playlistIndex != -1) {
      final updatedSongIds = List<String>.from(_playlists[playlistIndex].songIds)
        ..remove(songId);
      _playlists[playlistIndex] = _playlists[playlistIndex].copyWith(
        songIds: updatedSongIds,
        updatedAt: DateTime.now(),
      );
      await _storageService.savePlaylists(_playlists);
      notifyListeners();
    }
  }

  // Rename playlist
  Future<void> renamePlaylist(String playlistId, String newName) async {
    final playlistIndex = _playlists.indexWhere((p) => p.id == playlistId);
    if (playlistIndex != -1) {
      _playlists[playlistIndex] = _playlists[playlistIndex].copyWith(
        name: newName,
        updatedAt: DateTime.now(),
      );
      await _storageService.savePlaylists(_playlists);
      notifyListeners();
    }
  }

  // Get songs in playlist
  List<SongModel> getSongsInPlaylist(String playlistId) {
    final playlist = _playlists.firstWhere(
      (p) => p.id == playlistId,
      orElse: () => PlaylistModel(
        id: '',
        name: '',
        songIds: [],
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ),
    );
    
    return _allSongs.where((song) => playlist.songIds.contains(song.id)).toList();
  }
}