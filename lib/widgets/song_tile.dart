// lib/widgets/song_tile.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:on_audio_query/on_audio_query.dart';
import '../models/song_model.dart' as app_models;
import '../providers/playlist_provider.dart';
import '../utils/duration_formatter.dart';

class SongTile extends StatelessWidget {
  final app_models.SongModel song;
  final VoidCallback onTap;
  final Widget? trailing;

  const SongTile({
    Key? key,
    required this.song,
    required this.onTap,
    this.trailing,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      leading: _buildAlbumArt(),
      title: Text(
        song.title,
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.w500,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Row(
        children: [
          Expanded(
            child: Text(
              song.artist,
              style: TextStyle(color: Colors.grey),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          if (song.duration != null) ...[
            SizedBox(width: 8),
            Text(
              DurationFormatter.format(song.duration!),
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
          ],
        ],
      ),
      trailing: trailing ??
          IconButton(
            icon: Icon(Icons.more_vert, color: Colors.grey),
            onPressed: () {
              _showOptionsMenu(context);
            },
          ),
      onTap: onTap,
    );
  }

  Widget _buildAlbumArt() {
    final songId = int.tryParse(song.id);
    
    return Container(
      width: 50,
      height: 50,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(4),
        color: Color(0xFF282828),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: songId != null
            ? QueryArtworkWidget(
                id: songId,
                type: ArtworkType.AUDIO,
                artworkBorder: BorderRadius.zero,
                nullArtworkWidget: _buildPlaceholder(),
                keepOldArtwork: true,
                artworkFit: BoxFit.cover,
              )
            : _buildPlaceholder(),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Icon(Icons.music_note, color: Colors.grey);
  }

  void _showOptionsMenu(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Color(0xFF282828),
      builder: (context) {
        return Consumer<PlaylistProvider>(
          builder: (context, playlistProvider, child) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  leading: Icon(Icons.playlist_add, color: Colors.white),
                  title: Text(
                    'Add to playlist',
                    style: TextStyle(color: Colors.white),
                  ),
                  onTap: () {
                    Navigator.pop(context);
                    _showAddToPlaylistDialog(context, playlistProvider);
                  },
                ),
                ListTile(
                  leading: Icon(Icons.share, color: Colors.white),
                  title: Text('Share', style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(context);
                    // TODO: Implement share functionality
                  },
                ),
                ListTile(
                  leading: Icon(Icons.info_outline, color: Colors.white),
                  title: Text('Song info', style: TextStyle(color: Colors.white)),
                  onTap: () {
                    Navigator.pop(context);
                    _showSongInfo(context);
                  },
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showAddToPlaylistDialog(
    BuildContext context,
    PlaylistProvider playlistProvider,
  ) {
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
            child: Text('Cancel'),
          ),
        ],
      ),
    );
  }

  void _showSongInfo(BuildContext context) {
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
                DurationFormatter.format(song.duration!),
              ),
            if (song.fileSize != null)
              _buildInfoRow(
                'Size',
                '${(song.fileSize! / 1024 / 1024).toStringAsFixed(2)} MB',
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: TextStyle(
              color: Colors.grey,
              fontSize: 12,
            ),
          ),
          SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}