// lib/utils/color_extractor.dart
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:palette_generator/palette_generator.dart';

class ColorExtractor {
  static Future<Color> getDominantColor(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) {
      return Color(0xFF1DB954); // Default green
    }

    try {
      final file = File(imagePath);
      if (!await file.exists()) {
        return Color(0xFF1DB954);
      }

      final imageProvider = FileImage(file);
      final paletteGenerator = await PaletteGenerator.fromImageProvider(
        imageProvider,
        maximumColorCount: 20,
      );

      return paletteGenerator.dominantColor?.color ?? Color(0xFF1DB954);
    } catch (e) {
      print('Error extracting color: $e');
      return Color(0xFF1DB954);
    }
  }

  static Future<List<Color>> getColorPalette(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) {
      return [Color(0xFF1DB954), Color(0xFF191414)];
    }

    try {
      final file = File(imagePath);
      if (!await file.exists()) {
        return [Color(0xFF1DB954), Color(0xFF191414)];
      }

      final imageProvider = FileImage(file);
      final paletteGenerator = await PaletteGenerator.fromImageProvider(
        imageProvider,
        maximumColorCount: 20,
      );

      List<Color> colors = [];
      
      if (paletteGenerator.vibrantColor != null) {
        colors.add(paletteGenerator.vibrantColor!.color);
      }
      if (paletteGenerator.darkVibrantColor != null) {
        colors.add(paletteGenerator.darkVibrantColor!.color);
      }
      if (paletteGenerator.lightVibrantColor != null) {
        colors.add(paletteGenerator.lightVibrantColor!.color);
      }
      
      if (colors.isEmpty) {
        colors = [Color(0xFF1DB954), Color(0xFF191414)];
      }
      
      return colors;
    } catch (e) {
      print('Error extracting palette: $e');
      return [Color(0xFF1DB954), Color(0xFF191414)];
    }
  }
}