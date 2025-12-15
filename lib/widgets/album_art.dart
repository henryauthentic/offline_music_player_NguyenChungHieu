// lib/widgets/album_art.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:on_audio_query/on_audio_query.dart';

class AlbumArt extends StatelessWidget {
  final String? imagePath;
  final double size;
  final double borderRadius;

  const AlbumArt({
    Key? key,
    this.imagePath,
    this.size = 50,
    this.borderRadius = 4,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        color: Color(0xFF282828),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: _buildImage(),
      ),
    );
  }

  Widget _buildImage() {
    // If imagePath is a song ID, use QueryArtworkWidget
    if (imagePath != null && imagePath!.isNotEmpty) {
      final songId = int.tryParse(imagePath!);
      if (songId != null) {
        return QueryArtworkWidget(
          id: songId,
          type: ArtworkType.AUDIO,
          artworkBorder: BorderRadius.zero,
          nullArtworkWidget: _buildPlaceholder(),
          keepOldArtwork: true,
          artworkQuality: FilterQuality.high,
        );
      }
      
      // If it's a file path
      final file = File(imagePath!);
      return Image.file(
        file,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholder();
        },
      );
    }
    return _buildPlaceholder();
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Color(0xFF282828),
      child: Icon(
        Icons.music_note,
        color: Colors.grey,
        size: size * 0.5,
      ),
    );
  }
}