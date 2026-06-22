// audio_service.dart — TTS dioptimumkan untuk sebutan Bahasa Melayu yang jelas
// Kadar perlahan, sebutan silabik (suku kata demi suku kata)

import 'package:flutter_tts/flutter_tts.dart';
import 'package:flutter/foundation.dart';

class AudioService {
  static final AudioService _instance = AudioService._internal();
  factory AudioService() => _instance;
  AudioService._internal();

  final FlutterTts _tts = FlutterTts();
  bool _initialized = false;

  // ── Inisialisasi dengan tetapan BM ────────────────────────────────────────
  Future<void> init() async {
    if (_initialized) return;

    // Cuba ms-MY dahulu, fallback ke id-ID (Indonesia — sebutan hampir sama BM)
    final langs = await _tts.getLanguages as List?;
    final hasMalay = langs?.any((l) =>
        l.toString().toLowerCase().startsWith('ms')) ?? false;
    final hasIndo = langs?.any((l) =>
        l.toString().toLowerCase().startsWith('id')) ?? false;

    if (hasMalay) {
      await _tts.setLanguage('ms-MY');
      debugPrint('[TTS] Guna bahasa ms-MY');
    } else if (hasIndo) {
      await _tts.setLanguage('id-ID');
      debugPrint('[TTS] Guna bahasa id-ID (fallback)');
    } else {
      await _tts.setLanguage('en-US');
      debugPrint('[TTS] Guna bahasa en-US (fallback terakhir)');
    }

    await _tts.setSpeechRate(0.35);   // Sangat perlahan — jelas untuk disleksia
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.0);
    _initialized = true;
  }

  // ── Sebut perkataan penuh ──────────────────────────────────────────────────
  Future<void> speakWord(String word) async {
    await init();
    await _tts.stop();
    await Future.delayed(const Duration(milliseconds: 80));
    await _tts.speak(word);
  }

  // ── Sebut perkataan + eja suku kata (untuk modul mengeja) ─────────────────
  // Contoh: "nasi" → "nasi" → jeda → "na" → "si" → "nasi"
  Future<void> speakWordWithSpelling(String word) async {
    await init();
    await _tts.stop();
    await Future.delayed(const Duration(milliseconds: 80));

    // Sebut perkataan penuh dulu
    await _tts.speak(word);
    await Future.delayed(const Duration(milliseconds: 900));

    // Eja huruf demi huruf dengan jeda jelas
    final letters = word.split('');
    for (final letter in letters) {
      await _tts.speak(_betterPronounce(letter));
      await Future.delayed(const Duration(milliseconds: 520));
    }

    // Sebut sekali lagi selepas eja
    await Future.delayed(const Duration(milliseconds: 300));
    await _tts.speak(word);
  }

  // ── Sebut suku kata bergred (untuk KP4/KP9 suku kata) ─────────────────────
  // Contoh: "buku" → "bu" → "ku" → "buku"
  Future<void> speakWithSyllables(String word, List<String> syllables) async {
    await init();
    await _tts.stop();
    await Future.delayed(const Duration(milliseconds: 80));

    // Sebut perkataan penuh
    await _tts.speak(word);
    await Future.delayed(const Duration(milliseconds: 800));

    // Sebut suku kata satu persatu
    for (final syl in syllables) {
      await _tts.speak(syl);
      await Future.delayed(const Duration(milliseconds: 600));
    }

    // Sebut semula perkataan penuh
    await Future.delayed(const Duration(milliseconds: 200));
    await _tts.speak(word);
  }

  // ── Sebut arahan pendek ────────────────────────────────────────────────────
  Future<void> speakInstruction(String text) async {
    await init();
    await _tts.stop();
    await Future.delayed(const Duration(milliseconds: 100));
    await _tts.speak(text);
  }

  // ── Maklum balas positif ───────────────────────────────────────────────────
  Future<void> speakCorrect() async {
    await init();
    await _tts.stop();
    await Future.delayed(const Duration(milliseconds: 80));
    await _tts.speak('Betul! Bagus!');
  }

  // ── Maklum balas salah — sebut jawapan betul ──────────────────────────────
  Future<void> speakWrong(String correctWord) async {
    await init();
    await _tts.stop();
    await Future.delayed(const Duration(milliseconds: 80));
    await _tts.speak('Salah. Cuba lagi.');
    await Future.delayed(const Duration(milliseconds: 900));
    await _tts.speak(correctWord);
  }

  // ── Keputusan akhir ────────────────────────────────────────────────────────
  Future<void> speakResult(int correct, int total) async {
    await init();
    await _tts.stop();
    await Future.delayed(const Duration(milliseconds: 150));
    if (correct == total) {
      await _tts.speak('Syabas! Semua betul! Kamu hebat!');
    } else if (correct >= total ~/ 2) {
      await _tts.speak('Tahniah! Kamu dapat $correct betul. Cuba lagi!');
    } else {
      await _tts.speak('Jangan putus asa. Cuba sekali lagi ya!');
    }
  }

  Future<void> stop() async { await _tts.stop(); }

  // ── Bantuan sebutan huruf dalam BM ────────────────────────────────────────
  // TTS kadang-kala sebut huruf dalam cara Inggeris — ini membantu
  String _betterPronounce(String letter) {
    const Map<String, String> bmLetterSound = {
      'a': 'a',   'b': 'bi',  'c': 'si',  'd': 'di',
      'e': 'e',   'f': 'ef',  'g': 'ji',  'h': 'eic',
      'i': 'i',   'j': 'je',  'k': 'ke',  'l': 'el',
      'm': 'em',  'n': 'en',  'o': 'o',   'p': 'pi',
      'q': 'kiu', 'r': 'ar',  's': 'es',  't': 'ti',
      'u': 'u',   'v': 'vi',  'w': 'dabeliu', 'x': 'eks',
      'y': 'wai', 'z': 'zet',
    };
    return bmLetterSound[letter.toLowerCase()] ?? letter;
  }
}

final audioService = AudioService();
