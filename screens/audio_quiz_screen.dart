import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/game_state.dart';
import '../widgets/shared_widgets.dart';
import '../services/audio_service.dart';

class AudioQuizScreen extends StatefulWidget {
  const AudioQuizScreen({super.key});
  @override
  State<AudioQuizScreen> createState() => _AudioQuizScreenState();
}

class _AudioQuizScreenState extends State<AudioQuizScreen>
    with TickerProviderStateMixin {
  int _qIdx = 0, _correctCount = 0, _playCount = 0;
  String? _selected;
  bool _answered = false, _played = false, _playing = false, _init = false;
  late int _levelIndex;
  late List<WordQuestion> _questions;
  late AnimationController _waveCtrl, _pulseCtrl, _bounceCtrl;
  late Animation<double> _pulse, _bounce;

  @override
  void initState() {
    super.initState();
    _waveCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600));
    _pulseCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 800))
      ..repeat(reverse: true);
    _bounceCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _pulse = Tween(begin: 1.0, end: 1.15)
        .animate(CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeInOut));
    _bounce = CurvedAnimation(parent: _bounceCtrl, curve: Curves.elasticOut);
    audioService.init();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      final args = ModalRoute.of(context)!.settings.arguments as Map;
      _levelIndex = args['levelIndex'] as int;
      _questions = buildQuestions(_levelIndex + 1);
      _init = true;
      // Auto-mainkan audio soalan pertama selepas 1 saat
      Future.delayed(const Duration(milliseconds: 1000), _play);
    }
  }

  @override
  void dispose() {
    _waveCtrl.dispose();
    _pulseCtrl.dispose();
    _bounceCtrl.dispose();
    audioService.stop();
    super.dispose();
  }

  Color get _color => allLevels[_levelIndex].tabColor;
  int get _xpPer => (_levelIndex + 1) * 10;

  // ── Main semula audio ─────────────────────────────────────────────────────
  Future<void> _play() async {
    if (_answered || _playing) return;
    setState(() { _playing = true; _played = true; _playCount++; });

    // Animasi gelombang
    _waveCtrl.forward(from: 0).then((_) {
      if (mounted) setState(() => _playing = false);
    });

    // Sebut perkataan — kali pertama dengan ejaan, kali seterusnya perkataan sahaja
    final word = _questions[_qIdx].word;
    if (_playCount == 1) {
      // Kali pertama: sebut perkataan penuh sahaja
      await audioService.speakWord(word);
    } else {
      // Tekan ulang: sebut perlahan + huruf demi huruf
      await audioService.speakWordWithSpelling(word);
    }
  }

  // ── Pilih jawapan ─────────────────────────────────────────────────────────
  void _pick(String ans) {
    if (_answered || !_played) return;
    final ok = ans == _questions[_qIdx].word;
    setState(() { _selected = ans; _answered = true; });
    _bounceCtrl.forward(from: 0);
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
          setState(() {
            _qIdx++;
            _selected = null;
            _answered = false;
            _played = false;
            _playCount = 0;
          });
          // Auto-mainkan audio soalan seterusnya
          Future.delayed(const Duration(milliseconds: 700), _play);
        } else {
          context.read<GameState>().updateLevelProgress(_levelIndex + 1, 20);
          audioService.speakResult(_correctCount, _questions.length);
          Navigator.pushReplacementNamed(context, '/result', arguments: {
            'correct': _correctCount,
            'total': _questions.length,
            'xpEarned': _correctCount * _xpPer,
            'levelIndex': _levelIndex,
            'moduleRoute': '/audio-quiz',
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

  // ── Bina satu kad pilihan jawapan ───────────────────────────────────────────
  Widget _buildChoice(String c) {
    final state = _stateOf(c);
    final isLocked = !_played;

    Color bg, borderColor;
    switch (state) {
      case AnswerState.correct:
        bg = AppColors.greenLight; borderColor = AppColors.green; break;
      case AnswerState.wrong:
        bg = AppColors.redLight; borderColor = AppColors.red; break;
      default:
        bg = isLocked ? AppColors.navyCard : AppColors.white;
        borderColor = isLocked ? AppColors.divider : AppColors.border;
    }

    return Expanded(
      child: GestureDetector(
        onTap: (state == AnswerState.idle && !isLocked) ? () => _pick(c) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          margin: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: borderColor, width: 2),
            borderRadius: BorderRadius.circular(14),
            boxShadow: state == AnswerState.correct
                ? [BoxShadow(color: AppColors.green.withOpacity(0.3), blurRadius: 10)]
                : [],
          ),
          child: Opacity(
            opacity: isLocked ? 0.35 : 1.0,
            child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Text(emojiFor(c), style: const TextStyle(fontSize: 36)),
              const SizedBox(height: 5),
              Text(c,
                style: TextStyle(
                  fontWeight: FontWeight.w900,
                  fontSize: 14,
                  color: state == AnswerState.idle
                      ? (isLocked ? AppColors.muted : AppColors.textDark)
                      : AppColors.textDark,
                  letterSpacing: 0.4,
                ),
                textAlign: TextAlign.center,
              ),
              if (state != AnswerState.idle) ...[
                const SizedBox(height: 3),
                Icon(
                  state == AnswerState.correct ? Icons.check_circle : Icons.cancel,
                  color: state == AnswerState.correct ? AppColors.green : AppColors.red,
                  size: 18,
                ),
              ],
            ]),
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

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Column(children: [
        QuizTopBar(
          title: 'Kuiz Audio',
          current: _qIdx + 1,
          total: _questions.length,
          xp: game.xp,
          appLevel: game.appLevel,
          color: _color,
          onBack: () { audioService.stop(); Navigator.pop(context); },
        ),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Column(children: [

              // ── Panel arahan ──────────────────────────────────────────────
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                margin: const EdgeInsets.only(bottom: 12),
                decoration: BoxDecoration(
                  color: _color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: _color.withOpacity(0.3)),
                ),
                child: Row(children: [
                  Text('👂', style: const TextStyle(fontSize: 22)),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _played
                          ? 'Pilih gambar yang betul di bawah ⬇'
                          : 'Tekan butang besar untuk dengar perkataan',
                      style: TextStyle(
                        color: _color,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ]),
              ),

              // ── Butang MAIN AUDIO (besar, jelas) ─────────────────────────
              GestureDetector(
                onTap: _play,
                child: ScaleTransition(
                  scale: _played ? const AlwaysStoppedAnimation(1.0) : _pulse,
                  child: Container(
                    width: double.infinity,
                    height: 130,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: _playing
                            ? [_color, _color.withOpacity(0.7)]
                            : [_color.withOpacity(0.25), _color.withOpacity(0.15)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: _playing ? _color : _color.withOpacity(0.5),
                        width: _playing ? 3 : 2,
                      ),
                      boxShadow: _playing
                          ? [BoxShadow(color: _color.withOpacity(0.5), blurRadius: 30, spreadRadius: 4)]
                          : [],
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _playing ? Icons.volume_up_rounded : Icons.play_circle_filled_rounded,
                          color: _playing ? Colors.white : _color,
                          size: 60,
                        ),
                        const SizedBox(height: 8),
                        // Bar gelombang
                        _WaveBars(ctrl: _waveCtrl, color: _playing ? Colors.white : _color),
                        const SizedBox(height: 8),
                        Text(
                          _playing
                              ? 'Sedang sebut...'
                              : _played
                                  ? '🔁  Tekan untuk dengar semula'
                                  : '▶  TEKAN UNTUK DENGAR',
                          style: TextStyle(
                            color: _playing ? Colors.white : _color,
                            fontWeight: FontWeight.w900,
                            fontSize: _playing ? 13 : 14,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              // ── Label kali dengar ─────────────────────────────────────────
              if (_playCount > 1)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Text(
                    '🔁 Kamu dah dengar $_playCount kali  •  Kali ini ejaan pun disebut',
                    style: const TextStyle(color: AppColors.muted, fontSize: 11),
                    textAlign: TextAlign.center,
                  ),
                ),

              const SizedBox(height: 6),
              const Text(
                'PILIH GAMBAR DAN PERKATAAN YANG BETUL:',
                style: TextStyle(
                  color: AppColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 10),

              // ── 4 pilihan — 2 baris × 2 lajur (SENTIASA kelihatan) ──────
              Expanded(
                child: Column(children: [
                  Expanded(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    _buildChoice(q.choices[0]),
                    _buildChoice(q.choices[1]),
                  ])),
                  Expanded(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    _buildChoice(q.choices[2]),
                    _buildChoice(q.choices[3]),
                  ])),
                ]),
              ),

              // ── Petua bawah jika belum main ──────────────────────────────
              if (!_played)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock_outline, color: AppColors.muted, size: 14),
                      const SizedBox(width: 6),
                      const Text(
                        'Dengar dahulu sebelum pilih jawapan',
                        style: TextStyle(color: AppColors.muted, fontSize: 11),
                      ),
                    ],
                  ),
                ),
            ]),
          ),
        ),
      ]),
    );
  }
}

// ── Bar gelombang animasi ────────────────────────────────────────────────────
class _WaveBars extends StatelessWidget {
  final AnimationController ctrl;
  final Color color;
  static const _h = [6.0, 14.0, 10.0, 20.0, 8.0, 18.0, 5.0, 13.0, 18.0, 8.0, 15.0];
  const _WaveBars({required this.ctrl, required this.color});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List.generate(_h.length, (i) {
          final anim = CurvedAnimation(
              parent: ctrl,
              curve: Interval(i * 0.04, 0.6 + i * 0.03, curve: Curves.easeInOut));
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 2),
            child: AnimatedBuilder(
              animation: anim,
              builder: (_, __) => Container(
                width: 4,
                height: Tween(begin: 3.0, end: _h[i]).evaluate(anim),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.85),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          );
        }),
      );
}
