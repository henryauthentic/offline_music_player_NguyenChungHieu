// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/audio_provider.dart';
import 'providers/playlist_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/home_screen.dart';
import 'services/audio_player_service.dart';
import 'services/storage_service.dart';

Future<void> main() async {
  // Bắt buộc: đảm bảo Flutter engine đã khởi tạo
  WidgetsFlutterBinding.ensureInitialized();

  // (Tùy chọn) Thêm delay nhỏ để tránh lỗi activity null khi xin quyền quá sớm
  await Future.delayed(const Duration(milliseconds: 300));

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => AudioProvider(
            AudioPlayerService(),
            StorageService(),
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => PlaylistProvider(StorageService()),
        ),
        ChangeNotifierProvider(
          create: (_) => ThemeProvider(),
        ),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, child) {
          return MaterialApp(
            title: 'Offline Music Player',
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              brightness: Brightness.dark,
              primaryColor: const Color(0xFF1DB954),
              scaffoldBackgroundColor: const Color(0xFF191414),
              colorScheme: const ColorScheme.dark(
                primary: Color(0xFF1DB954),
                secondary: Color(0xFF1DB954),
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Color(0xFF191414),
                elevation: 0,
              ),
            ),
            home: HomeScreen(),
          );
        },
      ),
    );
  }
}
