import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/game_state.dart';
import '../widgets/shared_widgets.dart';
import '../services/audio_service.dart';

class ImageMatchScreen extends StatefulWidget {
  const ImageMatchScreen({super.key});
  @override
  State<ImageMatchScreen> createState() => _ImageMatchScreenState();
}

class _ImageMatchScreenState extends State<ImageMatchScreen> {
  int _qIdx = 0, _correctCount = 0;
  String? _selected;
  bool _answered = false, _init = false;
  late int _levelIndex;
  late List<WordQuestion> _questions;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      final args = ModalRoute.of(context)!.settings.arguments as Map;
      _levelIndex = args['levelIndex'] as int;
      _questions = buildQuestions(_levelIndex + 1);
      _init = true;
      audioService.init();
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) _speakQuestion();
      });
    }
  }

  @override
  void dispose() {
    audioService.stop();
    super.dispose();
  }

  void _speakQuestion() {
    audioService.speakInstruction('Apakah perkataan ini?');
    Future.delayed(const Duration(milliseconds: 900), () {
      if (mounted) audioService.speakWord(_questions[_qIdx].word);
    });
  }

  Color get _color => allLevels[_levelIndex].tabColor;
  int get _xpPer => (_levelIndex + 1) * 10;

  void _pick(String ans) {
    if (_answered) return;
    final ok = ans == _questions[_qIdx].word;
    setState(() { _selected = ans; _answered = true; });
    if (ok) {
      _correctCount++;
      audioService.speakCorrect();
    } else {
      audioService.speakWrong(_questions[_qIdx].word);
    }
    Future.delayed(const Duration(milliseconds: 1400), () => _navigate(ok));
  }

  void _navigate(bool ok) {
    if (!mounted) return;
    Navigator.pushNamed(context, '/feedback', arguments: {
      'correct': ok,
      'correctAnswer': _questions[_qIdx].word,
      'xpEarned': ok ? _xpPer : 0,
      'levelColor': _color,
      'onNext': () {
        Navigator.pop(context);
        if (_qIdx < _questions.length - 1) {
          setState(() { _qIdx++; _selected = null; _answered = false; });
          Future.delayed(const Duration(milliseconds: 600), () {
            if (mounted) _speakQuestion();
          });
        } else {
          context.read<GameState>().updateLevelProgress(_levelIndex + 1, 20);
          audioService.speakResult(_correctCount, _questions.length);
          Navigator.pushReplacementNamed(context, '/result', arguments: {
            'correct': _correctCount,
            'total': _questions.length,
            'xpEarned': _correctCount * _xpPer,
            'levelIndex': _levelIndex,
            'moduleRoute': '/image-match',
          });
        }
      },
    });
  }

  AnswerState _stateOf(String c) {
    if (!_answered) return AnswerState.idle;
    if (c == _questions[_qIdx].word) return AnswerState.correct;
    if (c == _selected) return AnswerState.wrong;
    return AnswerState.idle;
  }

  // Bina satu kad pilihan jawapan
  Widget _choiceCard(String c) {
    final state = _stateOf(c);
    Color bg, borderColor;
    switch (state) {
      case AnswerState.correct:
        bg = AppColors.greenLight; borderColor = AppColors.green; break;
      case AnswerState.wrong:
        bg = AppColors.redLight; borderColor = AppColors.red; break;
      default:
        bg = AppColors.white; borderColor = AppColors.border;
    }

    return Expanded(
      child: GestureDetector(
        onTap: state == AnswerState.idle ? () => _pick(c) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: borderColor, width: 2),
            borderRadius: BorderRadius.circular(14),
            boxShadow: state == AnswerState.correct
                ? [BoxShadow(color: AppColors.green.withOpacity(0.35), blurRadius: 12)]
                : [],
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Perkataan sahaja — TIADA emoji dalam pilihan jawapan
              Text(
                c,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 22,
                  color: AppColors.textDark,
                  letterSpacing: 1.2,
                ),
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
              ),
              // Ikon status betul/salah
              if (state != AnswerState.idle) ...[
                const SizedBox(height: 6),
                Icon(
                  state == AnswerState.correct ? Icons.check_circle : Icons.cancel,
                  color: state == AnswerState.correct ? AppColors.green : AppColors.red,
                  size: 22,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!_init) {
      return const Scaffold(
          backgroundColor: AppColors.bgDark,
          body: Center(child: CircularProgressIndicator(color: AppColors.gold)));
    }
    final q = _questions[_qIdx];
    final game = context.watch<GameState>();

    // Pastikan ada tepat 4 pilihan — debug guard
    assert(q.choices.length == 4, 'choices mesti 4, dapat ${q.choices.length}');

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Column(children: [
        QuizTopBar(
          title: 'Padankan Gambar',
          current: _qIdx + 1,
          total: _questions.length,
          xp: game.xp,
          appLevel: game.appLevel,
          color: _color,
          onBack: () { audioService.stop(); Navigator.pop(context); },
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 6, 14, 14),
            child: Column(children: [

              // ── Kad gambar utama ──────────────────────────────────────
              Expanded(
                flex: 5,
                child: GestureDetector(
                  onTap: _speakQuestion,
                  child: Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.navyCard,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: _color.withOpacity(0.45), width: 2),
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(q.emoji, style: const TextStyle(fontSize: 100)),
                      const SizedBox(height: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 7),
                        decoration: BoxDecoration(
                          color: _color.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: _color.withOpacity(0.4)),
                        ),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          Icon(Icons.volume_up_rounded, color: _color, size: 18),
                          const SizedBox(width: 8),
                          Text('TEKAN UNTUK DENGAR',
                              style: TextStyle(color: _color, fontSize: 12,
                                  fontWeight: FontWeight.w900)),
                        ]),
                      ),
                    ]),
                  ),
                ),
              ),

              const SizedBox(height: 10),
              const Text('PILIH PERKATAAN YANG BETUL:',
                  style: TextStyle(color: AppColors.muted, fontSize: 11,
                      fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              const SizedBox(height: 8),

              // ── 4 pilihan jawapan — 2 baris × 2 lajur ─────────────────
              // Guna Row + Expanded supaya SEMUA 4 kad SENTIASA kelihatan
              Expanded(
                flex: 4,
                child: Column(children: [
                  // Baris 1: pilihan 0 dan 1
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _choiceCard(q.choices[0]),
                        _choiceCard(q.choices[1]),
                      ],
                    ),
                  ),
                  // Baris 2: pilihan 2 dan 3
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _choiceCard(q.choices[2]),
                        _choiceCard(q.choices[3]),
                      ],
                    ),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ]),
    );
  }
}
