// lib/providers/audio_provider.dart
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import '../models/song_model.dart';
import '../services/audio_player_service.dart';
import '../services/storage_service.dart';
import '../services/recent_songs_service.dart';

class AudioProvider extends ChangeNotifier {
  final AudioPlayerService _audioService;
  final StorageService _storageService;
  final RecentSongsService _recentSongsService = RecentSongsService();

  List<SongModel> _playlist = [];
  int _currentIndex = 0;
  bool _isShuffleEnabled = false;
  LoopMode _loopMode = LoopMode.off;
  double _playbackSpeed = 1.0;

  AudioProvider(this._audioService, this._storageService) {
    _init();
  }

  // Getters
  List<SongModel> get playlist => _playlist;
  int get currentIndex => _currentIndex;
  SongModel? get currentSong =>
      _playlist.isEmpty ? null : _playlist[_currentIndex];
  bool get isShuffleEnabled => _isShuffleEnabled;
  LoopMode get loopMode => _loopMode;
  double get playbackSpeed => _playbackSpeed;

  Stream<Duration> get positionStream => _audioService.positionStream;
  Stream<Duration?> get durationStream => _audioService.durationStream;
  Stream<bool> get playingStream => _audioService.playingStream;
  Stream<PlaybackState> get playbackStateStream =>
      _audioService.playbackStateStream;

  // Initialize
  Future<void> _init() async {
    _isShuffleEnabled = await _storageService.getShuffleState();
    final repeatMode = await _storageService.getRepeatMode();
    _loopMode = LoopMode.values[repeatMode];
    await _audioService.setLoopMode(_loopMode);
    
    final volume = await _storageService.getVolume();
    await _audioService.setVolume(volume);
    
    _playbackSpeed = await _storageService.getPlaybackSpeed();
    await _audioService.setSpeed(_playbackSpeed);
  }

  // Restore last played song
  Future<void> restoreLastPlayed(List<SongModel> allSongs) async {
    final lastPlayedId = await _storageService.getLastPlayed();
    if (lastPlayedId != null) {
      final songIndex = allSongs.indexWhere((s) => s.id == lastPlayedId);
      if (songIndex != -1) {
        _playlist = allSongs;
        _currentIndex = songIndex;
        final song = _playlist[_currentIndex];
        await _audioService.loadAudio(song.filePath);
        
        // Restore last position
        final lastPosition = await _storageService.getLastPosition();
        if (lastPosition.inMilliseconds > 0) {
          await _audioService.seek(lastPosition);
        }
        
        notifyListeners();
      }
    }
  }

  // Set playlist
  Future<void> setPlaylist(List<SongModel> songs, int startIndex) async {
    _playlist = songs;
    _currentIndex = startIndex;
    await _playSongAtIndex(_currentIndex);
    notifyListeners();
  }

  // Play song at index
  Future<void> _playSongAtIndex(int index) async {
    if (index < 0 || index >= _playlist.length) return;

    _currentIndex = index;
    final song = _playlist[index];
    
    await _audioService.loadAudio(song.filePath);
    await _audioService.play();
    await _storageService.saveLastPlayed(song.id);
    await _recentSongsService.addToRecent(song.id);
    
    notifyListeners();
  }

  // Save current position periodically
  Future<void> saveCurrentPosition() async {
    if (_audioService.currentPosition.inSeconds > 0) {
      await _storageService.saveLastPosition(_audioService.currentPosition);
    }
  }

  // Play/Pause
  Future<void> playPause() async {
    if (_audioService.isPlaying) {
      await _audioService.pause();
      // Save position when paused
      await saveCurrentPosition();
    } else {
      await _audioService.play();
    }
    notifyListeners();
  }

  // Next song
  Future<void> next() async {
    if (_isShuffleEnabled) {
      _currentIndex = _getRandomIndex();
    } else {
      _currentIndex = (_currentIndex + 1) % _playlist.length;
    }
    await _playSongAtIndex(_currentIndex);
  }

  // Previous song
  Future<void> previous() async {
    if (_audioService.currentPosition.inSeconds > 3) {
      await _audioService.seek(Duration.zero);
    } else {
      if (_isShuffleEnabled) {
        _currentIndex = _getRandomIndex();
      } else {
        _currentIndex =
            (_currentIndex - 1 + _playlist.length) % _playlist.length;
      }
      await _playSongAtIndex(_currentIndex);
    }
  }

  // Seek
  Future<void> seek(Duration position) async {
    await _audioService.seek(position);
  }

  // Toggle shuffle
  Future<void> toggleShuffle() async {
    _isShuffleEnabled = !_isShuffleEnabled;
    await _storageService.saveShuffleState(_isShuffleEnabled);
    notifyListeners();
  }

  // Toggle repeat
  Future<void> toggleRepeat() async {
    switch (_loopMode) {
      case LoopMode.off:
        _loopMode = LoopMode.all;
        break;
      case LoopMode.all:
        _loopMode = LoopMode.one;
        break;
      case LoopMode.one:
        _loopMode = LoopMode.off;
        break;
    }
    
    await _audioService.setLoopMode(_loopMode);
    await _storageService.saveRepeatMode(_loopMode.index);
    notifyListeners();
  }

  // Set volume
  Future<void> setVolume(double volume) async {
    await _audioService.setVolume(volume);
    await _storageService.saveVolume(volume);
    notifyListeners();
  }

  // Set playback speed
  Future<void> setPlaybackSpeed(double speed) async {
    _playbackSpeed = speed;
    await _audioService.setSpeed(speed);
    await _storageService.savePlaybackSpeed(speed);
    notifyListeners();
  }

  // Get recent songs
  Future<List<String>> getRecentSongIds() async {
    return await _recentSongsService.getRecentSongs();
  }

  // Get random index
  int _getRandomIndex() {
    final random = DateTime.now().millisecondsSinceEpoch % _playlist.length;
    return random;
  }

  @override
  void dispose() {
    _audioService.dispose();
    super.dispose();
  }
}