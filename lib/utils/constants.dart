// lib/utils/constants.dart
import 'package:flutter/material.dart';

class AppConstants {
  // Colors
  static const Color primaryColor = Color(0xFF1DB954);
  static const Color backgroundColor = Color(0xFF191414);
  static const Color cardColor = Color(0xFF282828);
  static const Color whiteColor = Color(0xFFFFFFFF);
  static const Color greyColor = Colors.grey;

  // Sizes
  static const double miniPlayerHeight = 80.0;
  static const double mainControlSize = 48.0;
  static const double secondaryControlSize = 40.0;
  static const double albumArtRadius = 8.0;
  static const double screenPadding = 16.0;

  // Text Styles
  static const TextStyle titleStyle = TextStyle(
    color: whiteColor,
    fontSize: 28,
    fontWeight: FontWeight.bold,
  );

  static const TextStyle songTitleStyle = TextStyle(
    color: whiteColor,
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );

  static const TextStyle artistStyle = TextStyle(
    color: greyColor,
    fontSize: 14,
  );

  static const TextStyle nowPlayingTitleStyle = TextStyle(
    color: whiteColor,
    fontSize: 24,
    fontWeight: FontWeight.bold,
  );

  // Supported audio formats
  static const List<String> supportedFormats = [
    '.mp3',
    '.m4a',
    '.wav',
    '.flac',
    '.ogg',
    '.aac',
  ];

  // Error messages
  static const String permissionDeniedMessage = 
      'Storage permission is required to access music files';
  static const String noSongsMessage = 'No music found on your device';
  static const String loadingError = 'Error loading songs';
}