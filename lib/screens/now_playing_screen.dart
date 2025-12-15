import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:on_audio_query/on_audio_query.dart';
import 'package:share_plus/share_plus.dart';
import '../models/song_model.dart' as app_models;
import '../providers/audio_provider.dart';
import '../providers/playlist_provider.dart';
import '../services/audio_player_service.dart';
import '../services/storage_service.dart';
import '../widgets/player_controls.dart';
import '../widgets/progress_bar.dart';

class NowPlayingScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF191414),
      body: Consumer<AudioProvider>(
        builder: (context, provider, child) {
          final song = provider.currentSong;
          
          if (song == null) {
            return Center(
              child: Text(
                'No song playing',
                style: TextStyle(color: Colors.white),
              ),
            );
          }

          return SafeArea(
            child: SingleChildScrollView(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: MediaQuery.of(context).size.height -
                      MediaQuery.of(context).padding.top -
                      MediaQuery.of(context).padding.bottom,
                ),
                child: IntrinsicHeight(
                  child: Column(
                    children: [
                      // App Bar
                      _buildAppBar(context),
                      
                      Expanded(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 24),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // Album Art
                              _buildAlbumArt(song),
                              SizedBox(height: 24),
                              
                              // Song Info
                              _buildSongInfo(song),
                              SizedBox(height: 24),
                              
                              // Progress Bar
                              StreamBuilder<PlaybackState>(
                                stream: provider.playbackStateStream,
                                builder: (context, snapshot) {
                                  final state = snapshot.data;
                                  return ProgressBar(
                                    position: state?.position ?? Duration.zero,
                                    duration: state?.duration ?? Duration.zero,
                                    onSeek: (position) {
                                      provider.seek(position);
                                    },
                                  );
                                },
                              ),
                              
                              SizedBox(height: 16),
                              
                              // Player Controls
                              PlayerControls(provider: provider),
                              
                              SizedBox(height: 20),
                              
                              // Volume and Speed Controls
                              _buildVolumeControl(provider),
                              SizedBox(height: 12),
                              _buildSpeedControl(provider),
                              SizedBox(height: 16),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildVolumeControl(AudioProvider provider) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Icon(Icons.volume_down, color: Colors.grey, size: 18),
          SizedBox(width: 4),
          Expanded(
            child: FutureBuilder<double>(
              future: StorageService().getVolume(),
              builder: (context, snapshot) {
                final volume = snapshot.data ?? 1.0;
                return SliderTheme(
                  data: SliderThemeData(
                    trackHeight: 2,
                    thumbShape: RoundSliderThumbShape(enabledThumbRadius: 4),
                    overlayShape: RoundSliderOverlayShape(overlayRadius: 10),
                    activeTrackColor: Color(0xFF1DB954),
                    inactiveTrackColor: Colors.grey[800],
                    thumbColor: Colors.white,
                    overlayColor: Color(0xFF1DB954).withOpacity(0.3),
                  ),
                  child: Slider(
                    value: volume,
                    min: 0.0,
                    max: 1.0,
                    onChanged: (value) {
                      provider.setVolume(value);
                    },
                  ),
                );
              },
            ),
          ),
          SizedBox(width: 4),
          Icon(Icons.volume_up, color: Colors.grey, size: 18),
        ],
      ),
    );
  }

  Widget _buildSpeedControl(AudioProvider provider) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Icon(Icons.speed, color: Colors.grey, size: 18),
          SizedBox(width: 4),
          Text(
            '${provider.playbackSpeed.toStringAsFixed(1)}x',
            style: TextStyle(color: Colors.grey, fontSize: 11),
          ),
          Expanded(
            child: SliderTheme(
              data: SliderThemeData(
                trackHeight: 2,
                thumbShape: RoundSliderThumbShape(enabledThumbRadius: 4),
                overlayShape: RoundSliderOverlayShape(overlayRadius: 10),
                activeTrackColor: Color(0xFF1DB954),
                inactiveTrackColor: Colors.grey[800],
                thumbColor: Colors.white,
                overlayColor: Color(0xFF1DB954).withOpacity(0.3),
              ),
              child: Slider(
                value: provider.playbackSpeed,
                min: 0.5,
                max: 2.0,
                divisions: 6,
                onChanged: (value) {
                  provider.setPlaybackSpeed(value);
                },
              ),
            ),
          ),
          Text(
            '2.0x',
            style: TextStyle(color: Colors.grey, fontSize: 11),
          ),
        ],
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          IconButton(
            icon: Icon(
              Icons.keyboard_arrow_down,
              color: Colors.white,
              size: 32,
            ),
            onPressed: () => Navigator.pop(context),
          ),
          Text(
            'Now Playing',
            style: TextStyle(color: Colors.white, fontSize: 16),
          ),
          IconButton(
            icon: Icon(Icons.more_vert, color: Colors.white),
            onPressed: () {
              _showOptionsMenu(context);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildAlbumArt(app_models.SongModel song) {
    final songId = int.tryParse(song.id);
    final screenWidth = 300.0;
    
    return Container(
      width: screenWidth,
      height: screenWidth,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: songId != null
            ? QueryArtworkWidget(
                id: songId,
                type: ArtworkType.AUDIO,
                artworkBorder: BorderRadius.zero,
                nullArtworkWidget: _buildPlaceholder(),
                keepOldArtwork: true,
                artworkQuality: FilterQuality.high,
                artworkFit: BoxFit.cover,
              )
            : _buildPlaceholder(),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Color(0xFF282828),
      child: Icon(Icons.music_note, size: 100, color: Colors.grey),
    );
  }

  Widget _buildSongInfo(app_models.SongModel song) {
    return Column(
      children: [
        Text(
          song.title,
          style: TextStyle(
            color: Colors.white,
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        SizedBox(height: 8),
        Text(
          song.artist,
          style: TextStyle(
            color: Colors.grey,
            fontSize: 16,
          ),
          textAlign: TextAlign.center,
        ),
        if (song.album != null) ...[
          SizedBox(height: 4),
          Text(
            song.album!,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 14,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }

  void _showOptionsMenu(BuildContext context) {
    final currentSong = context.read<AudioProvider>().currentSong;
    if (currentSong == null) return;

    showModalBottomSheet(
      context: context,
      backgroundColor: Color(0xFF282828),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Consumer<PlaylistProvider>(
          builder: (context, playlistProvider, child) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Handle bar
                Container(
                  margin: EdgeInsets.only(top: 12, bottom: 8),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[600],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                
                ListTile(
                  leading: Icon(Icons.playlist_add, color: Colors.white),
                  title: Text(
                    'Add to playlist',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _showAddToPlaylistDialog(context, currentSong);
                  },
                ),
                
                ListTile(
                  leading: Icon(Icons.share, color: Colors.white),
                  title: Text('Share', style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(context);
                    _shareSong(currentSong);
                  },
                ),
                
                ListTile(
                  leading: Icon(Icons.info_outline, color: Colors.white),
                  title: Text('Song info', style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(context);
                    _showSongInfo(context, currentSong);
                  },
                ),
                
                SizedBox(height: 16),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddToPlaylistDialog(BuildContext context, app_models.SongModel song) {
    final playlistProvider = context.read<PlaylistProvider>();
    final playlists = playlistProvider.playlists;

    if (playlists.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No playlists available. Create one first!'),
          backgroundColor: Color(0xFF1DB954),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF282828),
        title: Text('Add to Playlist', style: TextStyle(color: Colors.white)),
        content: Container(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: playlists.length,
            itemBuilder: (context, index) {
              final playlist = playlists[index];
              return ListTile(
                leading: Icon(Icons.playlist_play, color: Color(0xFF1DB954)),
                title: Text(
                  playlist.name,
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () {
                  playlistProvider.addSongToPlaylist(playlist.id, song.id);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Added to ${playlist.name}'),
                      backgroundColor: Color(0xFF1DB954),
                    ),
                  );
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _shareSong(app_models.SongModel song) {
    final shareText = '🎵 ${song.title}\n🎤 ${song.artist}${song.album != null ? '\n💿 ${song.album}' : ''}';
    Share.share(shareText, subject: 'Check out this song!');
  }

  void _showSongInfo(BuildContext context, app_models.SongModel song) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF282828),
        title: Text('Song Info', style: TextStyle(color: Colors.white)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildInfoRow('Title', song.title),
            _buildInfoRow('Artist', song.artist),
            if (song.album != null) _buildInfoRow('Album', song.album!),
            if (song.duration != null)
              _buildInfoRow(
                'Duration',
                _formatDuration(song.duration!),
              ),
            if (song.fileSize != null)
              _buildInfoRow(
                'Size',
                '${(song.fileSize! / 1024 / 1024).toStringAsFixed(2)} MB',
              ),
            _buildInfoRow('Path', song.filePath),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close', style: TextStyle(color: Color(0xFF1DB954))),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  String _formatDuration(Duration duration) {
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    final minutes = twoDigits(duration.inMinutes.remainder(60));
    final seconds = twoDigits(duration.inSeconds.remainder(60));
    return '$minutes:$seconds';
  }
}