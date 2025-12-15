// lib/screens/artists_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/song_model.dart';
import '../providers/audio_provider.dart';
import '../widgets/song_tile.dart';
import '../widgets/mini_player.dart';

class ArtistsScreen extends StatelessWidget {
  final List<SongModel> songs;

  const ArtistsScreen({Key? key, required this.songs}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Group songs by artist
    final Map<String, List<SongModel>> artistMap = {};
    for (final song in songs) {
      if (!artistMap.containsKey(song.artist)) {
        artistMap[song.artist] = [];
      }
      artistMap[song.artist]!.add(song);
    }

    final artists = artistMap.keys.toList()..sort();

    return Scaffold(
      backgroundColor: Color(0xFF191414),
      appBar: AppBar(
        backgroundColor: Color(0xFF191414),
        title: Text('Artists'),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: artists.length,
              itemBuilder: (context, index) {
                final artist = artists[index];
                final artistSongs = artistMap[artist]!;
                
                return ListTile(
                  contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: Color(0xFF1DB954).withOpacity(0.2),
                    child: Icon(Icons.person, color: Color(0xFF1DB954)),
                  ),
                  title: Text(
                    artist,
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.w500),
                  ),
                  subtitle: Text(
                    '${artistSongs.length} songs',
                    style: TextStyle(color: Colors.grey),
                  ),
                  trailing: Icon(Icons.chevron_right, color: Colors.grey),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ArtistSongsScreen(
                          artist: artist,
                          songs: artistSongs,
                        ),
                      ),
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
      ),
    );
  }
}

class ArtistSongsScreen extends StatelessWidget {
  final String artist;
  final List<SongModel> songs;

  const ArtistSongsScreen({
    Key? key,
    required this.artist,
    required this.songs,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF191414),
      appBar: AppBar(
        backgroundColor: Color(0xFF191414),
        title: Text(artist),
      ),
      body: Column(
        children: [
          // Artist header
          Container(
            padding: EdgeInsets.all(24),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 50,
                  backgroundColor: Color(0xFF1DB954).withOpacity(0.2),
                  child: Icon(Icons.person, size: 50, color: Color(0xFF1DB954)),
                ),
                SizedBox(height: 16),
                Text(
                  artist,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Text(
                  '${songs.length} songs',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          ),
          // Play all button
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: ElevatedButton.icon(
              onPressed: () {
                context.read<AudioProvider>().setPlaylist(songs, 0);
              },
              icon: Icon(Icons.play_arrow),
              label: Text('Play All'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Color(0xFF1DB954),
                foregroundColor: Colors.white,
                minimumSize: Size(double.infinity, 48),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
              ),
            ),
          ),
          SizedBox(height: 16),
          // Songs list
          Expanded(
            child: ListView.builder(
              itemCount: songs.length,
              itemBuilder: (context, index) {
                return SongTile(
                  song: songs[index],
                  onTap: () {
                    context.read<AudioProvider>().setPlaylist(songs, index);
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
      ),
    );
  }
}