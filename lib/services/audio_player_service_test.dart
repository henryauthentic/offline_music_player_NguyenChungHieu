import 'package:flutter_test/flutter_test.dart';
import 'package:offline_music_player/services/audio_player_service.dart';

void main() {
  group('AudioPlayerService Tests', () {
    late AudioPlayerService service;

    setUp(() {
      service = AudioPlayerService();
    });

    tearDown(() {
      // ✅ Nếu dispose() là void thì chỉ gọi, KHÔNG await
      service.dispose();
    });

    test('Initial state is not playing', () {
      expect(service.isPlaying, false);
      expect(service.currentDuration, Duration.zero);
    });

    test('Load audio file successfully (mock)', () async {
      try {
        await service.loadAudio('assets/audio/sample_songs/sample.mp3');
        expect(true, isTrue); // ✅ Test pass nếu không lỗi
      } catch (e) {
        fail('loadAudio threw an error: $e');
      }
    });

    test('Play and pause toggle works', () async {
      await service.loadAudio('assets/audio/sample_songs/sample.mp3');

      // ✅ Gọi hàm void, không dùng expect cho giá trị trả về
      await service.play();
      expect(service.isPlaying, isTrue);

      await service.pause();
      expect(service.isPlaying, isFalse);
    });
  });
}
