import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/game_state.dart';
import '../widgets/shared_widgets.dart';
import '../services/audio_service.dart';

class SpellingScreen extends StatefulWidget {
  const SpellingScreen({super.key});
  @override
  State<SpellingScreen> createState() => _SpellingScreenState();
}

class _SpellingScreenState extends State<SpellingScreen> {
  int _qIdx = 0, _correctCount = 0;
  late List<String?> _slots;
  late List<bool> _used;
  bool _checked = false, _ok = false, _init = false;
  late int _levelIndex;
  late List<WordQuestion> _questions;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      final args = ModalRoute.of(context)!.settings.arguments as Map;
      _levelIndex = args['levelIndex'] as int;
      _questions  = buildQuestions(_levelIndex + 1);
      _loadQ();
      _init = true;
      audioService.init();
      Future.delayed(const Duration(milliseconds: 700), () {
        if (mounted) _speakCurrentWord();
      });
    }
  }

  @override
  void dispose() { audioService.stop(); super.dispose(); }

  void _speakCurrentWord() {
    final word = _questions[_qIdx].word;
    audioService.speakInstruction('Eja perkataan ini');
    Future.delayed(const Duration(milliseconds: 700), () {
      if (mounted) audioService.speakWordWithSpelling(word);
    });
  }

  void _loadQ() {
    final q = _questions[_qIdx];
    if (q.showHint) {
      _slots = List.generate(q.word.length, (i) => i == 0 ? q.word[0] : null);
      _used  = List.generate(q.tileBank.length, (_) => false);
      final firstLetter = q.word[0];
      for (int i = 0; i < q.tileBank.length; i++) {
        if (q.tileBank[i] == firstLetter && !_used[i]) { _used[i] = true; break; }
      }
    } else {
      _slots = List.generate(q.word.length, (_) => null);
      _used  = List.generate(q.tileBank.length, (_) => false);
    }
    _checked = false; _ok = false;
  }

  Color get _color => allLevels[_levelIndex].tabColor;
  int   get _xpPer => (_levelIndex + 1) * 12;

  void _place(int tileIdx) {
    if (_checked || _used[tileIdx]) return;
    final startIdx = _questions[_qIdx].showHint ? 1 : 0;
    final emptySlot = _slots.indexWhere((s) => s == null, startIdx);
    if (emptySlot == -1) return;
    setState(() { _slots[emptySlot] = _questions[_qIdx].tileBank[tileIdx]; _used[tileIdx] = true; });
  }

  void _remove(int slotIdx) {
    if (_checked) return;
    if (_questions[_qIdx].showHint && slotIdx == 0) return;
    if (_slots[slotIdx] == null) return;
    final letter = _slots[slotIdx]!;
    for (int i = 0; i < _questions[_qIdx].tileBank.length; i++) {
      if (_used[i] && _questions[_qIdx].tileBank[i] == letter) {
        setState(() { _slots[slotIdx] = null; _used[i] = false; });
        return;
      }
    }
  }

  void _reset() { if (_checked) return; _loadQ(); setState(() {}); }

  void _check() {
    if (_checked || _slots.contains(null)) return;
    final correct = _slots.join() == _questions[_qIdx].word;
    setState(() { _checked = true; _ok = correct; });
    if (correct) { _correctCount++; audioService.speakCorrect(); context.read<GameState>().incrementStreak(); }
    else { audioService.speakWrong(_questions[_qIdx].word); context.read<GameState>().resetStreak(); }
    Future.delayed(const Duration(milliseconds: 700), () => _navigate(correct));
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
          setState(() { _qIdx++; _loadQ(); });
          Future.delayed(const Duration(milliseconds: 700), () { if (mounted) _speakCurrentWord(); });
        } else {
          context.read<GameState>().updateLevelProgress(_levelIndex + 1, 20);
          Navigator.pushReplacementNamed(context, '/result', arguments: {
            'correct': _correctCount, 'total': _questions.length,
            'xpEarned': _correctCount * _xpPer,
            'levelIndex': _levelIndex, 'moduleRoute': '/spelling',
          });
        }
      },
    });
  }

  Color _slotBg(int i) {
    final isHintSlot = _questions[_qIdx].showHint && i == 0;
    if (isHintSlot) return _color.withOpacity(0.2);
    if (!_checked || _slots[i] == null) return AppColors.navyCard;
    return _ok ? AppColors.greenLight : AppColors.redLight;
  }

  Color _slotBorder(int i) {
    final isHintSlot = _questions[_qIdx].showHint && i == 0;
    if (isHintSlot) return _color;
    if (!_checked) return _slots[i] != null ? _color.withOpacity(0.6) : AppColors.divider;
    return _ok ? AppColors.green : AppColors.red;
  }

  @override
  Widget build(BuildContext context) {
    if (!_init) return Scaffold(backgroundColor: AppColors.bgDark,
      body: Center(child: CircularProgressIndicator(color: AppColors.gold)));

    final q         = _questions[_qIdx];
    final game      = context.watch<GameState>();
    final allFilled = !_slots.contains(null);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Column(children: [
        // ── Top bar ───────────────────────────────────────────────────────────
        QuizTopBar(
          title: 'Aktiviti Mengeja',
          current: _qIdx + 1, total: _questions.length,
          xp: game.xp, appLevel: game.appLevel,
          color: _color,
          onBack: () { audioService.stop(); Navigator.pop(context); },
        ),

        // ── Kandungan utama ────────────────────────────────────────────────────
        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            // ── Kad soalan — emoji + maklumat perkataan ──────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [_color.withOpacity(0.18), _color.withOpacity(0.06)],
                  begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: _color.withOpacity(0.35), width: 1.5),
              ),
              child: Row(children: [
                // Emoji besar
                Container(
                  width: 72, height: 72,
                  decoration: BoxDecoration(
                    color: AppColors.navyCard,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: _color.withOpacity(0.3)),
                    boxShadow: [BoxShadow(color: _color.withOpacity(0.2), blurRadius: 10)],
                  ),
                  child: Center(child: Text(q.emoji, style: const TextStyle(fontSize: 40))),
                ),
                const SizedBox(width: 14),
                // Maklumat perkataan
                Expanded(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('EJA PERKATAAN INI:',
                      style: TextStyle(color: _color.withOpacity(0.8),
                        fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.8)),
                    const SizedBox(height: 4),
                    Text(
                      q.showHint ? '${q.word[0]}${'_ ' * (q.word.length - 1)}'.trim() : '_ ' * q.word.length,
                      style: TextStyle(color: AppColors.white,
                        fontSize: 22, fontWeight: FontWeight.w900, letterSpacing: 3),
                    ),
                    const SizedBox(height: 4),
                    Row(children: [
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: AppColors.navyCard,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppColors.divider)),
                        child: Text('${q.word.length} huruf',
                          style: const TextStyle(color: AppColors.muted, fontSize: 10)),
                      ),
                      const SizedBox(width: 6),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: q.showHint
                            ? AppColors.green.withOpacity(0.15)
                            : AppColors.orange.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: q.showHint
                              ? AppColors.green.withOpacity(0.4)
                              : AppColors.orange.withOpacity(0.4))),
                        child: Text(
                          q.showHint ? '💡 Bantuan' : '🔥 Tiada Bantuan',
                          style: TextStyle(
                            color: q.showHint ? AppColors.green : AppColors.orange,
                            fontSize: 9, fontWeight: FontWeight.bold)),
                      ),
                    ]),
                  ],
                )),
                // Butang dengar
                GestureDetector(
                  onTap: _speakCurrentWord,
                  child: Container(
                    width: 44, height: 44,
                    decoration: BoxDecoration(
                      color: _color.withOpacity(0.2),
                      shape: BoxShape.circle,
                      border: Border.all(color: _color.withOpacity(0.5))),
                    child: Icon(Icons.volume_up_rounded, color: _color, size: 22),
                  ),
                ),
              ]),
            ),

            // ── Streak badge (jika ada) ───────────────────────────────────────
            if (game.streakCount > 1)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Center(child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.orange.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: AppColors.orange.withOpacity(0.4))),
                  child: Text('🔥 ${game.streakCount} jawapan betul berturut-turut!',
                    style: const TextStyle(color: AppColors.orange,
                      fontWeight: FontWeight.bold, fontSize: 11)),
                )),
              ),

            const SizedBox(height: 12),

            // ── Label slot ────────────────────────────────────────────────────
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('SUSUN HURUF:',
                style: TextStyle(color: AppColors.muted, fontSize: 11,
                  fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              GestureDetector(
                onTap: _reset,
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(Icons.refresh_rounded, color: _color.withOpacity(0.7), size: 14),
                  const SizedBox(width: 4),
                  Text('RESET', style: TextStyle(
                    color: _color.withOpacity(0.7), fontSize: 10, fontWeight: FontWeight.bold)),
                ]),
              ),
            ]),
            const SizedBox(height: 8),

            // ── Slot huruf — kotak jawapan ────────────────────────────────────
            Center(child: Wrap(
              spacing: 6, runSpacing: 6,
              alignment: WrapAlignment.center,
              children: List.generate(q.word.length, (i) {
                final isHint = q.showHint && i == 0;
                return GestureDetector(
                  onTap: () => _remove(i),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    width: 48, height: 54,
                    decoration: BoxDecoration(
                      color: _slotBg(i),
                      border: Border.all(color: _slotBorder(i), width: 2),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: _slots[i] != null && !_checked
                        ? [BoxShadow(color: _color.withOpacity(0.2), blurRadius: 6)]
                        : [],
                    ),
                    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(_slots[i] ?? '',
                        style: TextStyle(
                          color: isHint ? _color : AppColors.white,
                          fontWeight: FontWeight.w900, fontSize: 22)),
                      if (isHint && _slots[i] != null)
                        Container(width: 16, height: 2,
                          decoration: BoxDecoration(
                            color: _color, borderRadius: BorderRadius.circular(1))),
                    ]),
                  ),
                );
              }),
            )),

            const SizedBox(height: 12),

            // ── Label kad huruf ───────────────────────────────────────────────
            const Text('KAD HURUF — TEKAN UNTUK PILIH:',
              style: TextStyle(color: AppColors.muted, fontSize: 11,
                fontWeight: FontWeight.bold, letterSpacing: 0.5)),
            const SizedBox(height: 8),

            // ── Tile bank ─────────────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.navyCard,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider)),
              child: Wrap(
                alignment: WrapAlignment.center,
                spacing: 8, runSpacing: 8,
                children: List.generate(q.tileBank.length, (i) {
                  final used = _used[i];
                  return GestureDetector(
                    onTap: () => _place(i),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      width: 48, height: 48,
                      decoration: BoxDecoration(
                        color: used ? AppColors.bgDark : _color.withOpacity(0.18),
                        border: Border.all(
                          color: used ? AppColors.divider.withOpacity(0.3) : _color.withOpacity(0.6),
                          width: used ? 1 : 2),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: used ? [] : [
                          BoxShadow(color: _color.withOpacity(0.25), blurRadius: 6, offset: const Offset(0,2))
                        ],
                      ),
                      child: Center(child: Text(
                        used ? '' : q.tileBank[i],
                        style: TextStyle(
                          color: AppColors.white,
                          fontWeight: FontWeight.w900, fontSize: 22),
                      )),
                    ),
                  );
                }),
              ),
            ),

            const SizedBox(height: 12),

            // ── Butang semak ──────────────────────────────────────────────────
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: allFilled && !_checked ? _check : null,
                style: ElevatedButton.styleFrom(
                  backgroundColor: allFilled ? _color : AppColors.cardBg,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  elevation: allFilled ? 4 : 0,
                  shadowColor: allFilled ? _color.withOpacity(0.5) : null,
                ),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Text(allFilled ? '✅' : '⬜', style: const TextStyle(fontSize: 18)),
                  const SizedBox(width: 10),
                  Text(
                    allFilled ? 'SEMAK JAWAPAN' : 'ISI SEMUA HURUF DAHULU',
                    style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 0.5),
                  ),
                ]),
              ),
            ),
          ]),
        )),
      ]),
    );
  }
}
