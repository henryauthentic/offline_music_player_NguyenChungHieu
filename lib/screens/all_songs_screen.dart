// lib/screens/all_songs_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/song_model.dart';
import '../providers/audio_provider.dart';
import '../widgets/song_tile.dart';
import '../widgets/mini_player.dart';

class AllSongsScreen extends StatefulWidget {
  final List<SongModel> songs;

  const AllSongsScreen({Key? key, required this.songs}) : super(key: key);

  @override
  _AllSongsScreenState createState() => _AllSongsScreenState();
}

class _AllSongsScreenState extends State<AllSongsScreen> {
  List<SongModel> _filteredSongs = [];
  String _sortBy = 'title'; // title, artist, album

  @override
  void initState() {
    super.initState();
    _filteredSongs = widget.songs;
    _sortSongs();
  }

  void _sortSongs() {
    setState(() {
      switch (_sortBy) {
        case 'title':
          _filteredSongs.sort((a, b) => a.title.compareTo(b.title));
          break;
        case 'artist':
          _filteredSongs.sort((a, b) => a.artist.compareTo(b.artist));
          break;
        case 'album':
          _filteredSongs.sort((a, b) => 
            (a.album ?? '').compareTo(b.album ?? ''));
          break;
      }
    });
  }

  void _filterSongs(String query) {
    setState(() {
      if (query.isEmpty) {
        _filteredSongs = widget.songs;
      } else {
        _filteredSongs = widget.songs.where((song) {
          return song.title.toLowerCase().contains(query.toLowerCase()) ||
                 song.artist.toLowerCase().contains(query.toLowerCase()) ||
                 (song.album?.toLowerCase().contains(query.toLowerCase()) ?? false);
        }).toList();
      }
      _sortSongs();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF191414),
      appBar: AppBar(
        backgroundColor: Color(0xFF191414),
        title: Text('All Songs (${_filteredSongs.length})'),
        actions: [
          PopupMenuButton<String>(
            icon: Icon(Icons.sort),
            onSelected: (value) {
              setState(() {
                _sortBy = value;
                _sortSongs();
              });
            },
            itemBuilder: (context) => [
              PopupMenuItem(value: 'title', child: Text('Sort by Title')),
              PopupMenuItem(value: 'artist', child: Text('Sort by Artist')),
              PopupMenuItem(value: 'album', child: Text('Sort by Album')),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          // Search bar
          Padding(
            padding: EdgeInsets.all(16),
            child: TextField(
              style: TextStyle(color: Colors.white),
              decoration: InputDecoration(
                hintText: 'Search songs...',
                hintStyle: TextStyle(color: Colors.grey),
                prefixIcon: Icon(Icons.search, color: Colors.grey),
                filled: true,
                fillColor: Color(0xFF282828),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: _filterSongs,
            ),
          ),
          // Song list
          Expanded(
            child: _filteredSongs.isEmpty
                ? Center(
                    child: Text(
                      'No songs found',
                      style: TextStyle(color: Colors.grey, fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    itemCount: _filteredSongs.length,
                    itemBuilder: (context, index) {
                      return SongTile(
                        song: _filteredSongs[index],
                        onTap: () {
                          context.read<AudioProvider>().setPlaylist(
                                _filteredSongs,
                                index,
                              );
                        },
                      );
                    },
                  ),
          ),
          // Mini player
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