import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

abstract class SpeechService {
  bool get soundEnabled;
  String? get lastSpokenText;
  void setSoundEnabled(bool enabled);
  Future<void> speak(String text, {bool slow = false});
  Future<void> speakItem(
    String itemId,
    String fallbackText, {
    bool slow = false,
  });
  Future<void> speakTile(String tileText);
  Future<void> playClip(
    String clipKey,
    String fallbackText, {
    bool slow = false,
  });
  Future<void> playHijaiyah(String audioKey, String fallbackText);
  Future<void> playAlphabet(String letterKey, String fallbackText);
  Future<void> playNumber(String audioKey, String fallbackText);
  Future<void> stop();
}

class DeviceSpeechService implements SpeechService {
  DeviceSpeechService() {
    _configureTts();
  }

  final AudioPlayer _player = AudioPlayer();
  final FlutterTts _tts = FlutterTts();
  bool _soundEnabled = true;
  bool _ttsReady = false;
  String? _lastSpokenText;

  @override
  bool get soundEnabled => _soundEnabled;

  @override
  String? get lastSpokenText => _lastSpokenText;

  Future<void> _configureTts() async {
    try {
      await _tts.setLanguage('id-ID');
      await _tts.setPitch(1.0);
      await _tts.setVolume(1.0);

      // Prefer natural Indonesian neural/Google voices over robotic compact defaults.
      final rawVoices = await _tts.getVoices;
      if (rawVoices is List) {
        Map<String, String>? bestVoice;
        var bestScore = -1;

        for (final entry in rawVoices) {
          if (entry is! Map) continue;
          final locale = (entry['locale'] ?? '').toString().toLowerCase();
          final name = (entry['name'] ?? '').toString();
          final lowerName = name.toLowerCase();

          if (!locale.startsWith('id') && !lowerName.contains('indones')) {
            continue;
          }

          var score = 1;
          if (lowerName.contains('gadis') || lowerName.contains('neural')) {
            score = 10;
          } else if (lowerName.contains('google') &&
              (lowerName.contains('id') || lowerName.contains('indones'))) {
            score = 8;
          } else if (lowerName.contains('enhanced') ||
              lowerName.contains('premium')) {
            score = 7;
          } else if (lowerName.contains('damayanti')) {
            score = 5;
          }

          if (score > bestScore && name.isNotEmpty) {
            bestScore = score;
            bestVoice = {
              'name': name,
              'locale': (entry['locale'] ?? 'id-ID').toString(),
            };
          }
        }

        if (bestVoice != null) {
          await _tts.setVoice(bestVoice);
        }
      }

      _ttsReady = true;
    } catch (_) {
      _ttsReady = false;
    }
  }

  @override
  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
    if (!enabled) {
      stop();
    }
  }

  Future<bool> _playBundledAudio(
    String fileNameWithoutExt, {
    double playbackRate = 1.0,
  }) async {
    if (!_soundEnabled) return true;
    try {
      await _tts.stop();
      await _player.stop();
      await _player.setPlaybackRate(playbackRate);
      await _player.play(AssetSource('audio/$fileNameWithoutExt.mp3'));
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  Future<void> speakItem(
    String itemId,
    String fallbackText, {
    bool slow = false,
  }) async {
    _lastSpokenText = fallbackText;
    if (!_soundEnabled) return;

    final hasDedicatedSlow = slow && itemId.startsWith('kata_');
    final assetName = hasDedicatedSlow ? 'slow_$itemId' : 'item_$itemId';
    final rate = (slow && !hasDedicatedSlow) ? 0.82 : 1.0;

    final played = await _playBundledAudio(assetName, playbackRate: rate);
    if (!played) {
      await speak(fallbackText, slow: slow);
    }
  }

  @override
  Future<void> speakTile(String tileText) async {
    final normalized = tileText.trim().toLowerCase();
    _lastSpokenText = tileText;
    if (!_soundEnabled) return;

    final played = await _playBundledAudio('tile_$normalized');
    if (!played) {
      await speak(tileText);
    }
  }

  @override
  Future<void> playClip(
    String clipKey,
    String fallbackText, {
    bool slow = false,
  }) async {
    _lastSpokenText = fallbackText;
    if (!_soundEnabled) return;

    final played = await _playBundledAudio(
      clipKey,
      playbackRate: slow ? 0.85 : 1.0,
    );
    if (!played) {
      await speak(fallbackText, slow: slow);
    }
  }

  @override
  Future<void> playHijaiyah(String audioKey, String fallbackText) async {
    _lastSpokenText = fallbackText;
    if (!_soundEnabled) return;

    final played = await _playBundledAudio('hijaiyah/$audioKey');
    if (!played) {
      await speak(fallbackText);
    }
  }

  @override
  Future<void> playAlphabet(String letterKey, String fallbackText) async {
    _lastSpokenText = fallbackText;
    if (!_soundEnabled) return;

    final played =
        await _playBundledAudio('alphabet/alpha_${letterKey.toLowerCase()}');
    if (!played) {
      await speak(fallbackText);
    }
  }

  @override
  Future<void> playNumber(String audioKey, String fallbackText) async {
    _lastSpokenText = fallbackText;
    if (!_soundEnabled) return;

    final played = await _playBundledAudio('numbers/$audioKey');
    if (!played) {
      await speak(fallbackText);
    }
  }

  @override
  Future<void> speak(String text, {bool slow = false}) async {
    _lastSpokenText = text;
    if (!_soundEnabled) return;
    try {
      await _player.stop();
      if (!_ttsReady) {
        await _configureTts();
      }
      final normalRate = kIsWeb ? 0.94 : 0.48;
      final slowRate = kIsWeb ? 0.72 : 0.34;
      await _tts.setSpeechRate(slow ? slowRate : normalRate);
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {}
  }

  @override
  Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
    try {
      await _tts.stop();
    } catch (_) {}
  }
}

class SilentSpeechService implements SpeechService {
  bool _soundEnabled = true;
  String? _lastSpokenText;

  @override
  bool get soundEnabled => _soundEnabled;

  @override
  String? get lastSpokenText => _lastSpokenText;

  @override
  void setSoundEnabled(bool enabled) {
    _soundEnabled = enabled;
  }

  @override
  Future<void> speak(String text, {bool slow = false}) async {
    _lastSpokenText = text;
  }

  @override
  Future<void> speakItem(
    String itemId,
    String fallbackText, {
    bool slow = false,
  }) async {
    _lastSpokenText = fallbackText;
  }

  @override
  Future<void> speakTile(String tileText) async {
    _lastSpokenText = tileText;
  }

  @override
  Future<void> playClip(
    String clipKey,
    String fallbackText, {
    bool slow = false,
  }) async {
    _lastSpokenText = fallbackText;
  }

  @override
  Future<void> playHijaiyah(String audioKey, String fallbackText) async {
    _lastSpokenText = fallbackText;
  }

  @override
  Future<void> playAlphabet(String letterKey, String fallbackText) async {
    _lastSpokenText = fallbackText;
  }

  @override
  Future<void> playNumber(String audioKey, String fallbackText) async {
    _lastSpokenText = fallbackText;
  }

  @override
  Future<void> stop() async {}
}
