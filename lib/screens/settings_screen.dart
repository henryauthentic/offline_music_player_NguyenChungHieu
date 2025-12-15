// lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/audio_provider.dart';
import '../providers/theme_provider.dart';
import '../services/storage_service.dart';

class SettingsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF191414),
      appBar: AppBar(
        backgroundColor: Color(0xFF191414),
        title: Text('Settings'),
      ),
      body: ListView(
        children: [
          // Playback settings
          _buildSectionHeader('Playback'),
          Consumer<AudioProvider>(
            builder: (context, provider, child) {
              return Column(
                children: [
                  _buildVolumeSlider(context, provider),
                  _buildSpeedSlider(context, provider),
                ],
              );
            },
          ),
          Divider(color: Colors.grey[800]),
          
          // Appearance settings
          _buildSectionHeader('Appearance'),
          Consumer<ThemeProvider>(
            builder: (context, themeProvider, child) {
              return SwitchListTile(
                title: Text('Dark Mode', style: TextStyle(color: Colors.white)),
                subtitle: Text('Enable dark theme', style: TextStyle(color: Colors.grey)),
                value: themeProvider.isDarkMode,
                onChanged: (value) {
                  themeProvider.toggleTheme();
                },
                activeColor: Color(0xFF1DB954),
              );
            },
          ),
          Divider(color: Colors.grey[800]),
          
          // Storage settings
          _buildSectionHeader('Storage'),
          ListTile(
            leading: Icon(Icons.storage, color: Color(0xFF1DB954)),
            title: Text('Clear Cache', style: TextStyle(color: Colors.white)),
            subtitle: Text('Free up storage space', style: TextStyle(color: Colors.grey)),
            onTap: () {
              _showClearCacheDialog(context);
            },
          ),
          Divider(color: Colors.grey[800]),
          
          // About
          _buildSectionHeader('About'),
          ListTile(
            leading: Icon(Icons.info_outline, color: Color(0xFF1DB954)),
            title: Text('Version', style: TextStyle(color: Colors.white)),
            subtitle: Text('1.0.0', style: TextStyle(color: Colors.grey)),
          ),
          ListTile(
            leading: Icon(Icons.code, color: Color(0xFF1DB954)),
            title: Text('Open Source Licenses', style: TextStyle(color: Colors.white)),
            onTap: () {
              showLicensePage(
                context: context,
                applicationName: 'Offline Music Player',
                applicationVersion: '1.0.0',
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 24, 16, 8),
      child: Text(
        title,
        style: TextStyle(
          color: Color(0xFF1DB954),
          fontSize: 14,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildVolumeSlider(BuildContext context, AudioProvider provider) {
    return FutureBuilder<double>(
      future: StorageService().getVolume(),
      builder: (context, snapshot) {
        final currentVolume = snapshot.data ?? 1.0;
        return ListTile(
          leading: Icon(Icons.volume_up, color: Color(0xFF1DB954)),
          title: Text('Volume', style: TextStyle(color: Colors.white)),
          subtitle: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('${(currentVolume * 100).toInt()}%',
                   style: TextStyle(color: Colors.grey)),
              Slider(
                value: currentVolume,
                min: 0.0,
                max: 1.0,
                activeColor: Color(0xFF1DB954),
                inactiveColor: Colors.grey[800],
                onChanged: (value) {
                  provider.setVolume(value);
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSpeedSlider(BuildContext context, AudioProvider provider) {
    return ListTile(
      leading: Icon(Icons.speed, color: Color(0xFF1DB954)),
      title: Text('Playback Speed', style: TextStyle(color: Colors.white)),
      subtitle: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('${provider.playbackSpeed.toStringAsFixed(1)}x', 
               style: TextStyle(color: Colors.grey)),
          Slider(
            value: provider.playbackSpeed,
            min: 0.5,
            max: 2.0,
            divisions: 6,
            label: '${provider.playbackSpeed.toStringAsFixed(1)}x',
            activeColor: Color(0xFF1DB954),
            inactiveColor: Colors.grey[800],
            onChanged: (value) {
              provider.setPlaybackSpeed(value);
            },
          ),
        ],
      ),
    );
  }

  void _showClearCacheDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Color(0xFF282828),
        title: Text('Clear Cache', style: TextStyle(color: Colors.white)),
        content: Text(
          'This will clear all cached data. Continue?',
          style: TextStyle(color: Colors.grey),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              // Implement cache clearing
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Cache cleared successfully'),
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