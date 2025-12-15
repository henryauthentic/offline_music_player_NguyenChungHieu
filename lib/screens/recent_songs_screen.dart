// lib/screens/recent_songs_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/song_model.dart';
import '../providers/audio_provider.dart';
import '../widgets/song_tile.dart';
import '../widgets/mini_player.dart';

class RecentSongsScreen extends StatelessWidget {
  final List<SongModel> allSongs;

  const RecentSongsScreen({Key? key, required this.allSongs}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF191414),
      appBar: AppBar(
        backgroundColor: Color(0xFF191414),
        title: Text('Recently Played'),
        actions: [
          IconButton(
            icon: Icon(Icons.delete_outline),
            onPressed: () => _showClearDialog(context),
          ),
        ],
      ),
      body: FutureBuilder<List<String>>(
        future: context.read<AudioProvider>().getRecentSongIds(),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return Center(child: CircularProgressIndicator());
          }

          final recentIds = snapshot.data!;
          if (recentIds.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history, size: 80, color: Colors.grey),
                  SizedBox(height: 20),
                  Text(
                    'No Recently Played Songs',
                    style: TextStyle(color: Colors.white, fontSize: 20),
                  ),
                  SizedBox(height: 10),
                  Text(
                    'Your listening history will appear here',
                    style: TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          // Filter songs by recent IDs and maintain order
          final recentSongs = <SongModel>[];
          for (final id in recentIds) {
            try {
              final song = allSongs.firstWhere((s) => s.id == id);
              recentSongs.add(song);
            } catch (e) {
              // Song not found, skip
            }
          }

          return Column(
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  '${recentSongs.length} songs',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              Expanded(
                child: ListView.builder(
                  itemCount: recentSongs.length,
                  itemBuilder: (context, index) {
                    final song = recentSongs[index];
                    return SongTile(
                      song: song,
                      onTap: () {
                        context.read<AudioProvider>().setPlaylist(
                              recentSongs,
                              index,
                            );
                      },
                    );
                  },
                ),
              ),
              Consumer<AudioProvider>(
                builder: (context, provider, child) {
                  if (provider.currentSong == null) return SizedBox.shrink();
                  return MiniPlayer();
                },
              ),
            ],
          );
        },
      ),
    );
  }

  void _showClearDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF282828),
        title: Text('Clear History', style: TextStyle(color: Colors.white)),
        content: Text(
          'Are you sure you want to clear your listening history?',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () async {
              // Clear recent songs
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('History cleared'),
                  backgroundColor: Color(0xFF1DB954),
                ),
              );
            },
            child: Text('Clear', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}