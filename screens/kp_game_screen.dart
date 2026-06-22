import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/game_state.dart';
import '../services/audio_service.dart';

// ═══════════════════════════════════════════════════════════════════════════════
// KP GAME SCREEN — Mini-game penilaian penguasaan untuk setiap KP
// Setiap KP ada jenis game berbeza mengikut kemahiran yang diuji
// ═══════════════════════════════════════════════════════════════════════════════

class KpGameScreen extends StatefulWidget {
  const KpGameScreen({super.key});
  @override
  State<KpGameScreen> createState() => _KpGameScreenState();
}

class _KpGameScreenState extends State<KpGameScreen>
    with TickerProviderStateMixin {
  late int _levelIndex;
  late LevelInfo _level;
  late List<_GameQuestion> _questions;
  late AnimationController _successCtrl;
  late AnimationController _shakeCtrl;
  late Animation<double> _shakeAnim;

  int _qIdx = 0;
  int _score = 0;
  int _lives = 3;
  String? _selected;
  bool _answered = false;
  bool _init = false;
  int _streak = 0;
  int _bestStreak = 0;
  List<bool> _results = [];

  @override
  void initState() {
    super.initState();
    _successCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 600));
    _shakeCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 400));
    _shakeAnim = Tween(begin: 0.0, end: 1.0).animate(
        CurvedAnimation(parent: _shakeCtrl, curve: Curves.elasticIn));
    audioService.init();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_init) {
      final args = ModalRoute.of(context)!.settings.arguments as Map;
      _levelIndex = args['levelIndex'] as int;
      _level = allLevels[_levelIndex];
      _questions = _buildGameQuestions(_level.level);
      _init = true;
      Future.delayed(const Duration(milliseconds: 800), () {
        if (mounted) _speakQuestion();
      });
    }
  }

  @override
  void dispose() {
    _successCtrl.dispose();
    _shakeCtrl.dispose();
    audioService.stop();
    super.dispose();
  }

  void _speakQuestion() {
    if (!mounted || _qIdx >= _questions.length) return;
    final q = _questions[_qIdx];
    audioService.speakInstruction(q.instruction);
    if (q.word.isNotEmpty) {
      Future.delayed(const Duration(milliseconds: 1200), () {
        if (mounted) audioService.speakWord(q.word);
      });
    }
  }

  void _pick(String ans) {
    if (_answered) return;
    final q = _questions[_qIdx];
    final correct = ans == q.answer;

    setState(() {
      _selected = ans;
      _answered = true;
      _results.add(correct);
    });

    if (correct) {
      _score += q.points;
      _streak++;
      if (_streak > _bestStreak) _bestStreak = _streak;
      _successCtrl.forward(from: 0);
      audioService.speakCorrect();
    } else {
      _lives--;
      _streak = 0;
      _shakeCtrl.forward(from: 0);
      audioService.speakWrong(q.answer);
    }

    Future.delayed(const Duration(milliseconds: 1300), () {
      if (!mounted) return;
      if (_lives <= 0) {
        _showGameOver();
      } else if (_qIdx >= _questions.length - 1) {
        _showResult();
      } else {
        setState(() {
          _qIdx++;
          _selected = null;
          _answered = false;
        });
        Future.delayed(const Duration(milliseconds: 600), _speakQuestion);
      }
    });
  }

  void _showResult() {
    final pct = (_score / _maxScore * 100).round();
    final mastered = pct >= 80;

    if (mastered) {
      context.read<GameState>().updateLevelProgress(_level.level, 40);
    }

    Navigator.pushReplacementNamed(context, '/kp-result', arguments: {
      'score': _score,
      'maxScore': _maxScore,
      'pct': pct,
      'mastered': mastered,
      'bestStreak': _bestStreak,
      'results': _results,
      'levelIndex': _levelIndex,
      'kpCode': _level.kpCode,
      'kpTitle': _level.subtitle,
    });
  }

  void _showGameOver() {
    Navigator.pushReplacementNamed(context, '/kp-result', arguments: {
      'score': _score,
      'maxScore': _maxScore,
      'pct': (_score / _maxScore * 100).round(),
      'mastered': false,
      'bestStreak': _bestStreak,
      'results': _results,
      'levelIndex': _levelIndex,
      'kpCode': _level.kpCode,
      'kpTitle': _level.subtitle,
      'gameOver': true,
    });
  }

  int get _maxScore => _questions.fold(0, (s, q) => s + q.points);

  @override
  Widget build(BuildContext context) {
    if (!_init || _questions.isEmpty) {
      return const Scaffold(
          backgroundColor: AppColors.bgDark,
          body: Center(child: CircularProgressIndicator(color: AppColors.gold)));
    }

    final q = _questions[_qIdx];
    final color = _level.tabColor;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Column(children: [
        // ── Header ──────────────────────────────────────────────────────────
        _buildHeader(color, q),

        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(children: [

            // ── Kad soalan ─────────────────────────────────────────────────
            AnimatedBuilder(
              animation: _shakeAnim,
              builder: (ctx, child) => Transform.translate(
                offset: Offset(sin(_shakeAnim.value * pi * 6) * 8, 0),
                child: child,
              ),
              child: _buildQuestionCard(q, color),
            ),

            const SizedBox(height: 16),

            // ── Pilihan jawapan ────────────────────────────────────────────
            _buildChoices(q, color),

            const SizedBox(height: 12),

            // ── Streak info ────────────────────────────────────────────────
            if (_streak >= 3)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: AppColors.orange.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: AppColors.orange.withOpacity(0.4))),
                child: Text('🔥 Streak $_streak! Teruskan!',
                  style: const TextStyle(color: AppColors.orange,
                    fontWeight: FontWeight.bold, fontSize: 12)),
              ),
          ]),
        )),
      ]),
    );
  }

  Widget _buildHeader(Color color, _GameQuestion q) {
    return Container(
      color: AppColors.bgDark,
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 8,
        left: 16, right: 16, bottom: 12),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Row(children: [
          // Butang balik
          GestureDetector(
            onTap: () { audioService.stop(); Navigator.pop(context); },
            child: Container(
              padding: const EdgeInsets.all(7),
              decoration: BoxDecoration(
                color: AppColors.navyCard, borderRadius: BorderRadius.circular(9),
                border: Border.all(color: AppColors.divider)),
              child: const Icon(Icons.arrow_back, color: AppColors.white, size: 16)),
          ),
          const SizedBox(width: 10),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.2), borderRadius: BorderRadius.circular(6)),
                child: Text(_level.kpCode,
                  style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(width: 6),
              Text('Penilaian ${_level.subtitle}',
                style: const TextStyle(color: AppColors.white,
                  fontWeight: FontWeight.bold, fontSize: 13)),
            ]),
          ])),
          // Nyawa
          Row(mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) => Padding(
              padding: const EdgeInsets.only(left: 4),
              child: Text(i < _lives ? '❤️' : '🖤',
                style: const TextStyle(fontSize: 18)),
            )),
          ),
          const SizedBox(width: 10),
          // Skor
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.15),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: AppColors.gold.withOpacity(0.3))),
            child: Text('$_score XP',
              style: const TextStyle(color: AppColors.gold,
                fontWeight: FontWeight.w900, fontSize: 13)),
          ),
        ]),
        const SizedBox(height: 10),
        // Progress soalan
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('SOALAN ${_qIdx + 1} / ${_questions.length}',
            style: const TextStyle(color: AppColors.muted, fontSize: 10,
              fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          Text('${((_qIdx + 1) / _questions.length * 100).round()}%',
            style: TextStyle(color: color, fontSize: 10, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 4),
        ClipRRect(
          borderRadius: BorderRadius.circular(10),
          child: LinearProgressIndicator(
            value: (_qIdx + 1) / _questions.length,
            minHeight: 6, backgroundColor: AppColors.divider,
            valueColor: AlwaysStoppedAnimation(color)),
        ),
      ]),
    );
  }

  Widget _buildQuestionCard(_GameQuestion q, Color color) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [color.withOpacity(0.18), color.withOpacity(0.06)],
          begin: Alignment.topLeft, end: Alignment.bottomRight),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.4), width: 1.5)),
      child: Column(children: [
        // Badge jenis soalan
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
          decoration: BoxDecoration(
            color: color.withOpacity(0.15),
            borderRadius: BorderRadius.circular(20)),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            Text(q.typeIcon, style: const TextStyle(fontSize: 14)),
            const SizedBox(width: 6),
            Text(q.typeName, style: TextStyle(color: color,
              fontSize: 11, fontWeight: FontWeight.bold)),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: AppColors.gold.withOpacity(0.2),
                borderRadius: BorderRadius.circular(8)),
              child: Text('+${q.points} XP',
                style: const TextStyle(color: AppColors.gold,
                  fontSize: 9, fontWeight: FontWeight.bold)),
            ),
          ]),
        ),
        const SizedBox(height: 16),

        // Gambar/Emoji soalan
        if (q.displayEmoji.isNotEmpty) ...[
          Text(q.displayEmoji, style: const TextStyle(fontSize: 72)),
          const SizedBox(height: 12),
        ],

        // Soalan teks
        Text(q.question, style: const TextStyle(
          color: AppColors.white, fontSize: 17,
          fontWeight: FontWeight.bold, height: 1.4),
          textAlign: TextAlign.center),

        // Perkataan / butang audio
        if (q.word.isNotEmpty) ...[
          const SizedBox(height: 12),
          if (q.isAudioQuestion) ...[
            // AUDIO QUESTION: hanya butang volume besar, TIADA teks perkataan
            GestureDetector(
              onTap: () => audioService.speakWord(q.word),
              child: Container(
                width: 90, height: 90,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: color.withOpacity(0.5), width: 2.5),
                  boxShadow: [BoxShadow(color: color.withOpacity(0.3), blurRadius: 20)]),
                child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Icon(Icons.volume_up_rounded, color: color, size: 42),
                  const SizedBox(height: 4),
                  Text('TEKAN', style: TextStyle(color: color,
                    fontSize: 9, fontWeight: FontWeight.bold)),
                ]),
              ),
            ),
            const SizedBox(height: 6),
            Text('Tekan butang untuk dengar perkataan',
              style: const TextStyle(color: AppColors.muted, fontSize: 11)),
          ] else if (q.showWord) ...[
            // BUKAN audio: tunjuk perkataan + butang volume kecil
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.navyCard,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: color.withOpacity(0.4))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                GestureDetector(
                  onTap: () => audioService.speakWord(q.word),
                  child: Icon(Icons.volume_up_rounded, color: color, size: 20)),
                const SizedBox(width: 10),
                Text(q.word, style: TextStyle(
                  color: color, fontSize: 24, fontWeight: FontWeight.w900,
                  letterSpacing: 2)),
              ]),
            ),
          ],
        ],
      ]),
    );
  }

  Widget _buildChoices(_GameQuestion q, Color color) {
    // Grid 2x2 untuk 4 pilihan, list untuk lain
    if (q.choices.length == 4) {
      return Column(children: [
        Row(children: [
          _choiceCard(q, q.choices[0], color),
          const SizedBox(width: 10),
          _choiceCard(q, q.choices[1], color),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          _choiceCard(q, q.choices[2], color),
          const SizedBox(width: 10),
          _choiceCard(q, q.choices[3], color),
        ]),
      ]);
    }
    return Column(
      children: q.choices.map((c) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: SizedBox(width: double.infinity,
          child: _choiceCard(q, c, color, wide: true)),
      )).toList(),
    );
  }

  Widget _choiceCard(_GameQuestion q, String c, Color color, {bool wide = false}) {
    final isCorrect = _answered && c == q.answer;
    final isWrong   = _answered && c == _selected && c != q.answer;

    Color bg, borderCol;
    if (isCorrect)      { bg = AppColors.greenLight; borderCol = AppColors.green; }
    else if (isWrong)   { bg = AppColors.redLight;   borderCol = AppColors.red;   }
    else                { bg = AppColors.white;       borderCol = AppColors.border; }

    // Hanya tunjuk emoji jika pilihan adalah perkataan BM yang ada dalam wordEmoji
    // Jangan tunjuk emoji untuk pilihan seperti "KV+KV", "2", "ba+tu", dll.
    final emoji = emojiFor(c);
    final showEmoji = emoji != '📝' &&
        !c.contains('+') &&
        !RegExp(r'^\d+$').hasMatch(c) &&
        !c.contains('KV') &&
        !c.contains('V+') &&
        c.length > 1;

    return Expanded(
      child: GestureDetector(
        onTap: !_answered ? () => _pick(c) : null,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          // Ketinggian TETAP untuk semua kotak — tiada overflow
          height: wide ? 56 : 90,
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
          decoration: BoxDecoration(
            color: bg, borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderCol, width: 2),
            boxShadow: isCorrect ? [
              BoxShadow(color: AppColors.green.withOpacity(0.3), blurRadius: 12)
            ] : []),
          child: Column(mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center, children: [
            // Emoji (hanya jika betul-betul ada dalam map)
            if (showEmoji) ...[
              Text(emoji, style: const TextStyle(fontSize: 26)),
              const SizedBox(height: 3),
            ],
            // Teks pilihan — elipsis jika terlalu panjang
            Flexible(child: Text(c,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: wide ? 14 : (c.length > 10 ? 11 : 14),
                color: AppColors.textDark, letterSpacing: 0.3),
              textAlign: TextAlign.center,
              maxLines: 2, overflow: TextOverflow.ellipsis)),
            // Ikon status
            if (isCorrect) const Icon(Icons.check_circle,
              color: AppColors.green, size: 14),
            if (isWrong) const Icon(Icons.cancel,
              color: AppColors.red, size: 14),
          ]),
        ),
      ),
    );
  }
}

// ═══════════════════════════════════════════════════════════════════════════════
// MODEL SOALAN GAME
// ═══════════════════════════════════════════════════════════════════════════════

class _GameQuestion {
  final String typeIcon, typeName, instruction, question, word, answer, displayEmoji;
  final List<String> choices;
  final int points;
  final bool showWord;
  // isAudioQuestion = true → tunjuk butang volume SAHAJA, TIADA teks perkataan
  bool get isAudioQuestion => typeName.contains('Audio') || typeName.contains('Dengar') || typeName.contains('Imlak');

  _GameQuestion({
    required this.typeIcon, required this.typeName,
    required this.instruction, required this.question,
    required this.word, required this.answer,
    required this.choices, required this.displayEmoji,
    this.points = 10, this.showWord = true,
  });
}

// ═══════════════════════════════════════════════════════════════════════════════
// PEMBINA SOALAN MENGIKUT KP
// ═══════════════════════════════════════════════════════════════════════════════

List<_GameQuestion> _buildGameQuestions(int level) {
  final rng = Random();
  final words = List<String>.from(allWords[level] ?? [])..shuffle();
  final pool  = words.take(min(words.length, 20)).toList();

  switch (level) {
    case 1: return _kp1Questions(pool, rng);   // Vokal
    case 2: return _kp2Questions(pool, rng);   // Konsonan
    case 3: return _kp4Questions(pool, rng);   // Suku kata KV
    case 4: return _kp5Questions(pool, rng);   // KV+KV
    case 5: return _kp6Questions(pool, rng);   // V+KV
    case 6: return _kp9Questions(pool, rng);   // KVK
    case 7: return _kp11Questions(pool, rng);  // KV+KVK
    case 8: return _kp13Questions(pool, rng);  // KVK+KVK
    case 9: return _kp7Questions(pool, rng);   // KV+KV+KV
    case 10: return _kp18Questions(pool, rng); // KV+KVKK
    case 11: return _kp31Questions(rng);       // Ayat mudah
    default: return _kp5Questions(pool, rng);
  }
}

// ── KP1: Kenal Pasti Huruf Vokal ──────────────────────────────────────────────
List<_GameQuestion> _kp1Questions(List<String> words, Random rng) {
  final vowels = ['a','e','i','o','u'];
  final questions = <_GameQuestion>[];

  // Q1-5: Cari huruf vokal pertama dalam perkataan
  for (int i = 0; i < 5 && i < words.length; i++) {
    final w = words[i];
    final firstVowel = w[0]; // KP1 words all start with vowel
    final wrong = vowels.where((v) => v != firstVowel).toList()..shuffle();
    questions.add(_GameQuestion(
      typeIcon: '🔍', typeName: 'Kenal Pasti Vokal',
      instruction: 'Apakah huruf vokal pertama dalam perkataan ini?',
      question: 'Apakah huruf vokal yang bermula perkataan ini?',
      word: w, answer: firstVowel, showWord: true,
      displayEmoji: emojiFor(w),
      choices: ([firstVowel, wrong[0], wrong[1], wrong[2]]..shuffle()),
      points: 10,
    ));
  }

  // Q6-8: Pilih perkataan yang bermula vokal yang betul
  for (final v in ['a','i','u']) {
    final correct = words.where((w) => w.startsWith(v)).toList();
    final wrong = words.where((w) => !w.startsWith(v)).toList()..shuffle();
    if (correct.isEmpty || wrong.length < 3) continue;
    final ans = correct[rng.nextInt(correct.length)];
    questions.add(_GameQuestion(
      typeIcon: '🎯', typeName: 'Pilih Perkataan',
      instruction: 'Pilih perkataan yang bermula dengan huruf "$v"',
      question: 'Perkataan mana yang bermula dengan huruf vokal "$v"?',
      word: '', answer: ans, showWord: false,
      displayEmoji: v == 'a' ? '🅰️' : v == 'i' ? '🇮' : '🔵',
      choices: ([ans, wrong[0], wrong[1], wrong[2]]..shuffle()),
      points: 15,
    ));
  }

  // Q9-10: Kira bilangan vokal dalam perkataan
  final countWords = [words[0], words[1]];
  for (final w in countWords) {
    final count = w.split('').where((c) => 'aeiouAEIOU'.contains(c)).length;
    final wrong = [count-1, count+1, count+2].where((n) => n > 0 && n != count).toList();
    questions.add(_GameQuestion(
      typeIcon: '🔢', typeName: 'Kira Vokal',
      instruction: 'Berapa banyak huruf vokal dalam perkataan ini?',
      question: 'Kira huruf vokal: a, e, i, o, u',
      word: w, answer: '$count', showWord: true,
      displayEmoji: emojiFor(w),
      choices: (['$count', '${wrong[0]}', '${wrong.length > 1 ? wrong[1] : count+3}',
        '${wrong.length > 2 ? wrong[2] : count+4}']..shuffle()),
      points: 20,
    ));
  }

  return questions..shuffle();
}

// ── KP2: Kenal Pasti Huruf Konsonan ──────────────────────────────────────────
List<_GameQuestion> _kp2Questions(List<String> words, Random rng) {
  final questions = <_GameQuestion>[];
  final consonantPairs = [['b','d'],['p','q'],['m','n'],['k','h'],['g','j']];

  // Q1-5: Kenal pasti huruf konsonan pertama
  for (int i = 0; i < 5 && i < words.length; i++) {
    final w = words[i];
    final firstConsonant = w[0];
    final others = ['m','b','s','k','p','r','t','d','n','l']
        .where((c) => c != firstConsonant).toList()..shuffle();
    questions.add(_GameQuestion(
      typeIcon: '🔍', typeName: 'Kenal Pasti Konsonan',
      instruction: 'Apakah huruf pertama perkataan ini?',
      question: 'Huruf konsonan pertama dalam perkataan ini?',
      word: w, answer: firstConsonant, showWord: true,
      displayEmoji: emojiFor(w),
      choices: ([firstConsonant, others[0], others[1], others[2]]..shuffle()),
      points: 10,
    ));
  }

  // Q6-8: Bezakan b/d, p/q (huruf yang selalu dikeliru)
  for (final pair in consonantPairs.take(3)) {
    final target = pair[rng.nextInt(2)];
    final wordWithTarget = words.where((w) => w.startsWith(target)).toList();
    if (wordWithTarget.isEmpty) continue;
    final ans = wordWithTarget[0];
    final other = pair[target == pair[0] ? 1 : 0];
    final wrongWords = words.where((w) => w.startsWith(other)).toList();
    if (wrongWords.length < 3) continue;
    questions.add(_GameQuestion(
      typeIcon: '🎯', typeName: 'Bezakan Huruf',
      instruction: 'Pilih perkataan yang bermula dengan huruf "$target"',
      question: 'Mana satu bermula dengan "$target"? (Bukan "$other")',
      word: '', answer: ans, showWord: false,
      displayEmoji: target == 'b' ? '📖' : target == 'd' ? '🎲' : '🔤',
      choices: ([ans, wrongWords[0], wrongWords.length > 1 ? wrongWords[1] : words[0],
        wrongWords.length > 2 ? wrongWords[2] : words[1]]..shuffle()),
      points: 20,
    ));
  }

  // Q9-10: Padankan gambar dengan huruf pertama
  for (int i = 5; i < 7 && i < words.length; i++) {
    final w = words[i];
    final first = w[0];
    final others = ['m','b','s','k','p','r','t','d','n','l']
        .where((c) => c != first).toList()..shuffle();
    questions.add(_GameQuestion(
      typeIcon: '🖼️', typeName: 'Padankan Gambar',
      instruction: 'Gambar apakah ini? Huruf apakah yang bermula?',
      question: 'Pilih huruf konsonan pertama untuk gambar ini:',
      word: '', answer: first, showWord: false,
      displayEmoji: emojiFor(w),
      choices: ([first, others[0], others[1], others[2]]..shuffle()),
      points: 15,
    ));
  }

  return questions..shuffle();
}

// ── KP4: Suku Kata KV ─────────────────────────────────────────────────────────
List<_GameQuestion> _kp4Questions(List<String> words, Random rng) {
  final questions = <_GameQuestion>[];
  final syllables = ['ba','ca','du','ka','ta','la','su','na','ki','lu','mo','re','pi','fo','ze'];

  // Q1-5: Pilih gambar berdasarkan suku kata
  for (int i = 0; i < 5 && i < words.length; i++) {
    final w = words[i];
    final syl = w.substring(0, 2); // suku kata pertama
    final wrong = words.where((x) => x != w && x.substring(0,2) != syl).toList()..shuffle();
    if (wrong.length < 3) continue;
    questions.add(_GameQuestion(
      typeIcon: '🔡', typeName: 'Suku Kata KV',
      instruction: 'Susun suku kata ini menjadi perkataan!',
      question: 'Perkataan apakah yang terbentuk dari suku kata ini?',
      word: '${w.substring(0,2)}+${w.substring(2)}',
      answer: w, showWord: true,
      displayEmoji: emojiFor(w),
      choices: ([w, wrong[0], wrong[1], wrong[2]]..shuffle()),
      points: 15,
    ));
  }

  // Q6-8: Lengkapkan suku kata
  for (int i = 5; i < 8 && i < words.length; i++) {
    final w = words[i];
    final half = w.substring(0, 2);
    final rest = w.substring(2);
    final wrongSyl = syllables.where((s) => s != rest).toList()..shuffle();
    questions.add(_GameQuestion(
      typeIcon: '✏️', typeName: 'Lengkap Suku Kata',
      instruction: 'Lengkapkan perkataan dengan suku kata yang betul',
      question: '"$half + ___ " = ?  Pilih suku kata yang betul:',
      word: w, answer: rest, showWord: false,
      displayEmoji: emojiFor(w),
      choices: ([rest, wrongSyl[0], wrongSyl[1], wrongSyl[2]]..shuffle()),
      points: 20,
    ));
  }

  // Q9-10: Berapa suku kata?
  for (int i = 0; i < 2 && i < words.length; i++) {
    final w = words[i];
    final count = 2; // KP4 words all have 2 syllables
    questions.add(_GameQuestion(
      typeIcon: '🔢', typeName: 'Kira Suku Kata',
      instruction: 'Tepuk tangan ikut suku kata perkataan ini!',
      question: 'Berapa suku kata dalam perkataan "$w"?',
      word: w, answer: '$count', showWord: true,
      displayEmoji: emojiFor(w),
      choices: (['1', '2', '3', '4']..shuffle()),
      points: 10,
    ));
  }

  return questions..shuffle();
}

// ── KP5: Perkataan KV+KV ─────────────────────────────────────────────────────
List<_GameQuestion> _kp5Questions(List<String> words, Random rng) {
  final questions = <_GameQuestion>[];

  // Q1-5: Padankan gambar dengan perkataan
  for (int i = 0; i < 5 && i < words.length; i++) {
    final w = words[i];
    final wrong = words.where((x) => x != w).toList()..shuffle();
    if (wrong.length < 3) continue;
    questions.add(_GameQuestion(
      typeIcon: '🖼️', typeName: 'Padankan Gambar',
      instruction: 'Apakah nama gambar ini?',
      question: 'Pilih perkataan yang betul untuk gambar ini:',
      word: '', answer: w, showWord: false,
      displayEmoji: emojiFor(w),
      choices: ([w, wrong[0], wrong[1], wrong[2]]..shuffle()),
      points: 10,
    ));
  }

  // Q6-8: Dengar dan pilih (audio)
  for (int i = 5; i < 8 && i < words.length; i++) {
    final w = words[i];
    final wrong = words.where((x) => x != w).toList()..shuffle();
    if (wrong.length < 3) continue;
    questions.add(_GameQuestion(
      typeIcon: '🔊', typeName: 'Kuiz Audio',
      instruction: 'Dengar perkataan dan pilih ejaan yang betul!',
      question: 'Tekan 🔊 untuk dengar, kemudian pilih ejaan betul:',
      word: w, answer: w, showWord: false,
      displayEmoji: '🔊',
      choices: ([w, wrong[0], wrong[1], wrong[2]]..shuffle()),
      points: 15,
    ));
  }

  // Q9-10: Struktur suku kata
  for (int i = 0; i < 2 && i < words.length; i++) {
    final w = words[i];
    final syl1 = w.substring(0, 2);
    final syl2 = w.substring(2);
    questions.add(_GameQuestion(
      typeIcon: '🔡', typeName: 'Bahagikan Suku Kata',
      instruction: 'Bahagikan perkataan kepada suku kata!',
      question: 'Perkataan "$w" dibahagi kepada:',
      word: w, answer: '$syl1+$syl2', showWord: true,
      displayEmoji: emojiFor(w),
      choices: (['$syl1+$syl2','${w[0]}+${w.substring(1)}',
        '${w.substring(0,1)}+${w.substring(1,3)}+${w.substring(3)}',
        '$syl2+$syl1']..shuffle()),
      points: 20,
    ));
  }

  return questions..shuffle();
}

// ── KP6: Perkataan V+KV ───────────────────────────────────────────────────────
List<_GameQuestion> _kp6Questions(List<String> words, Random rng) {
  final questions = <_GameQuestion>[];

  for (int i = 0; i < min(8, words.length); i++) {
    final w = words[i];
    final wrong = words.where((x) => x != w).toList()..shuffle();
    if (wrong.length < 3) continue;
    final isAudio = i >= 4;
    questions.add(_GameQuestion(
      typeIcon: isAudio ? '🔊' : '🖼️',
      typeName: isAudio ? 'Kuiz Audio' : 'Padankan Gambar',
      instruction: isAudio
          ? 'Dengar dan pilih perkataan yang bermula vokal!'
          : 'Pilih perkataan V+KV yang betul!',
      question: isAudio
          ? 'Tekan 🔊 untuk dengar, pilih ejaan betul:'
          : 'Perkataan apakah yang bermula dengan vokal?',
      word: isAudio ? w : '', answer: w, showWord: isAudio,
      displayEmoji: isAudio ? '🔊' : emojiFor(w),
      choices: ([w, wrong[0], wrong[1], wrong[2]]..shuffle()),
      points: isAudio ? 15 : 10,
    ));
  }

  // Soalan struktur
  if (words.length >= 2) {
    final w = words[0];
    questions.add(_GameQuestion(
      typeIcon: '🔤', typeName: 'Struktur Perkataan',
      instruction: 'Kenal pasti struktur perkataan ini!',
      question: 'Apakah struktur suku kata perkataan "$w"?',
      word: w, answer: 'V+KV', showWord: true,
      displayEmoji: emojiFor(w),
      choices: (['V+KV','KV+KV','KVK','KV+KVK']..shuffle()),
      points: 20,
    ));
  }

  return questions..shuffle();
}

// ── KP9: Suku Kata KVK ────────────────────────────────────────────────────────
List<_GameQuestion> _kp9Questions(List<String> words, Random rng) {
  final questions = <_GameQuestion>[];

  for (int i = 0; i < min(8, words.length); i++) {
    final w = words[i];
    final wrong = words.where((x) => x != w).toList()..shuffle();
    if (wrong.length < 3) continue;
    questions.add(_GameQuestion(
      typeIcon: i < 4 ? '🖼️' : '🔊',
      typeName: i < 4 ? 'Padankan Gambar' : 'Dengar & Pilih',
      instruction: i < 4 ? 'Padankan gambar dengan perkataan KVK!' : 'Dengar perkataan KVK!',
      question: i < 4 ? 'Apakah perkataan untuk gambar ini?' : 'Pilih perkataan yang kamu dengar:',
      word: i >= 4 ? w : '', answer: w, showWord: i >= 4,
      displayEmoji: i < 4 ? emojiFor(w) : '🔊',
      choices: ([w, wrong[0], wrong[1], wrong[2]]..shuffle()),
      points: 15,
    ));
  }

  // Soalan suku kata KVK
  if (words.isNotEmpty) {
    questions.add(_GameQuestion(
      typeIcon: '🔡', typeName: 'Kenal Pasti KVK',
      instruction: 'Suku kata mana yang berstruktur KVK?',
      question: 'Pilih suku kata yang berstruktur Konsonan+Vokal+Konsonan:',
      word: '', answer: 'tam', showWord: false,
      displayEmoji: '🔤',
      choices: (['tam','ba','su','ka']..shuffle()),
      points: 20,
    ));
  }

  return questions..shuffle();
}

// ── KP11: Perkataan KV+KVK ───────────────────────────────────────────────────
List<_GameQuestion> _kp11Questions(List<String> words, Random rng) {
  final questions = <_GameQuestion>[];

  for (int i = 0; i < min(8, words.length); i++) {
    final w = words[i];
    final wrong = words.where((x) => x != w).toList()..shuffle();
    if (wrong.length < 3) continue;
    questions.add(_GameQuestion(
      typeIcon: i % 2 == 0 ? '🖼️' : '🔊',
      typeName: i % 2 == 0 ? 'Padankan Gambar' : 'Dengar & Pilih',
      instruction: 'Kenal pasti perkataan KV+KVK!',
      question: i % 2 == 0 ? 'Apakah perkataan untuk gambar ini?' : 'Pilih perkataan yang kamu dengar:',
      word: i % 2 != 0 ? w : '', answer: w, showWord: i % 2 != 0,
      displayEmoji: i % 2 == 0 ? emojiFor(w) : '🔊',
      choices: ([w, wrong[0], wrong[1], wrong[2]]..shuffle()),
      points: 15,
    ));
  }

  // Lengkapkan ayat
  final ayat = [
    ['Ini _____ adik.', 'katak', 'bola','meja','susu'],
    ['_____ ibu warna biru.', 'kotak', 'nasi','ayam','buku'],
  ];
  for (final a in ayat) {
    questions.add(_GameQuestion(
      typeIcon: '📝', typeName: 'Lengkap Ayat',
      instruction: 'Pilih perkataan yang sesuai untuk melengkapkan ayat!',
      question: a[0], word: '', answer: a[1], showWord: false,
      displayEmoji: '📝',
      choices: ([a[1],a[2],a[3],a[4]]..shuffle()),
      points: 20,
    ));
  }

  return questions..shuffle();
}

// ── KP13: Perkataan KVK+KVK ──────────────────────────────────────────────────
List<_GameQuestion> _kp13Questions(List<String> words, Random rng) {
  final questions = <_GameQuestion>[];

  for (int i = 0; i < min(7, words.length); i++) {
    final w = words[i];
    final wrong = words.where((x) => x != w).toList()..shuffle();
    if (wrong.length < 3) continue;
    questions.add(_GameQuestion(
      typeIcon: i < 3 ? '🖼️' : '🔊',
      typeName: i < 3 ? 'Padankan Gambar' : 'Imlak Audio',
      instruction: i < 3 ? 'Padankan gambar!' : 'Dengar dan pilih ejaan betul!',
      question: i < 3 ? 'Perkataan apakah untuk gambar ini?' : 'Pilih ejaan yang betul:',
      word: i >= 3 ? w : '', answer: w, showWord: i >= 3,
      displayEmoji: i < 3 ? emojiFor(w) : '🔊',
      choices: ([w, wrong[0], wrong[1], wrong[2]]..shuffle()),
      points: i >= 3 ? 20 : 15,
    ));
  }

  // Frasa KVK+KVK
  final frasa = [
    ['Warnakan ___ hijau.', 'rumput', 'coklat','cermin','biskut'],
    ['___ itu manis.', 'coklat', 'sampan','rambut','cangkul'],
  ];
  for (final f in frasa) {
    questions.add(_GameQuestion(
      typeIcon: '📝', typeName: 'Lengkap Frasa',
      instruction: 'Pilih perkataan yang betul!',
      question: f[0], word: '', answer: f[1], showWord: false,
      displayEmoji: '📝',
      choices: ([f[1],f[2],f[3],f[4]]..shuffle()),
      points: 20,
    ));
  }

  return questions..shuffle();
}

// ── KP7: Perkataan KV+KV+KV ──────────────────────────────────────────────────
List<_GameQuestion> _kp7Questions(List<String> words, Random rng) {
  final questions = <_GameQuestion>[];

  for (int i = 0; i < min(7, words.length); i++) {
    final w = words[i];
    final wrong = words.where((x) => x != w).toList()..shuffle();
    if (wrong.length < 3) continue;
    questions.add(_GameQuestion(
      typeIcon: i < 3 ? '🖼️' : '🔊',
      typeName: i < 3 ? 'Padankan Gambar' : 'Dengar & Pilih',
      instruction: 'Kenal pasti perkataan KV+KV+KV!',
      question: i < 3 ? 'Apakah perkataan untuk gambar ini?' : 'Pilih perkataan yang kamu dengar:',
      word: i >= 3 ? w : '', answer: w, showWord: i >= 3,
      displayEmoji: i < 3 ? emojiFor(w) : '🔊',
      choices: ([w, wrong[0], wrong[1], wrong[2]]..shuffle()),
      points: 15,
    ));
  }

  // Lengkap ayat KP7
  final ayat = [
    ['Buah _____ hijau.', 'kelapa', 'kereta','pelita','menara'],
    ['Adik duduk atas _____.', 'kerusi', 'kereta','kelapa','pelita'],
    ['_____ itu tinggi.', 'menara', 'kelapa','kerusi','kereta'],
  ];
  for (final a in ayat) {
    questions.add(_GameQuestion(
      typeIcon: '📝', typeName: 'Lengkap Ayat',
      instruction: 'Pilih perkataan KV+KV+KV yang sesuai!',
      question: a[0], word: '', answer: a[1], showWord: false,
      displayEmoji: '📝',
      choices: ([a[1],a[2],a[3],a[4]]..shuffle()),
      points: 20,
    ));
  }

  return questions..shuffle();
}

// ── KP18: Perkataan KV+KVKK ──────────────────────────────────────────────────
List<_GameQuestion> _kp18Questions(List<String> words, Random rng) {
  final questions = <_GameQuestion>[];

  for (int i = 0; i < min(6, words.length); i++) {
    final w = words[i];
    final wrong = words.where((x) => x != w).toList()..shuffle();
    if (wrong.length < 3) continue;
    questions.add(_GameQuestion(
      typeIcon: i % 2 == 0 ? '🖼️' : '🔊',
      typeName: i % 2 == 0 ? 'Padankan Gambar' : 'Dengar & Pilih',
      instruction: 'Kenal pasti perkataan KV+KVKK!',
      question: i % 2 == 0 ? 'Apakah perkataan ini?' : 'Pilih perkataan yang kamu dengar:',
      word: i % 2 != 0 ? w : '', answer: w, showWord: i % 2 != 0,
      displayEmoji: i % 2 == 0 ? emojiFor(w) : '🔊',
      choices: ([w, wrong[0], wrong[1], wrong[2]]..shuffle()),
      points: 15,
    ));
  }

  // Ayat bergred KP18
  final ayat = [
    ['Ini _____.', 'kucing', 'payung','pisang','jagung'],
    ['Ini _____ ibu.', 'payung', 'kucing','pisang','bintang'],
    ['_____ masak warna kuning.', 'pisang', 'kucing','payung','jagung'],
    ['Bapa tanam _____ di ladang.', 'jagung', 'pisang','kucing','payung'],
  ];
  for (final a in ayat) {
    questions.add(_GameQuestion(
      typeIcon: '📖', typeName: 'Ayat Bergred',
      instruction: 'Pilih perkataan KV+KVKK yang sesuai!',
      question: a[0], word: '', answer: a[1], showWord: false,
      displayEmoji: '📖',
      choices: ([a[1],a[2],a[3],a[4]]..shuffle()),
      points: 20,
    ));
  }

  return questions..shuffle();
}

// ── KP31: Ayat Mudah ─────────────────────────────────────────────────────────
List<_GameQuestion> _kp31Questions(Random rng) {
  return [
    _GameQuestion(
      typeIcon: '📖', typeName: 'Baca Ayat',
      instruction: 'Lengkapkan ayat mudah ini!',
      question: 'Adik suka _____ kaya.',
      word: '', answer: 'roti', showWord: false,
      displayEmoji: '🍞',
      choices: (['roti','susu','nasi','kek']..shuffle()), points: 15),
    _GameQuestion(
      typeIcon: '📖', typeName: 'Baca Ayat',
      instruction: 'Lengkapkan ayat mudah ini!',
      question: 'Raju makan _____ keju.',
      word: '', answer: 'kek', showWord: false,
      displayEmoji: '🎂',
      choices: (['kek','roti','nasi','susu']..shuffle()), points: 15),
    _GameQuestion(
      typeIcon: '🔀', typeName: 'Susun Ayat',
      instruction: 'Susun perkataan menjadi ayat yang betul!',
      question: 'Susun: [nuri] [burung] [dahan] [hinggap] [di]',
      word: '', answer: 'Burung nuri hinggap di dahan.',
      showWord: false, displayEmoji: '🦜',
      choices: (['Burung nuri hinggap di dahan.',
        'Nuri dahan hinggap burung di.',
        'Di dahan burung hinggap nuri.',
        'Hinggap burung di nuri dahan.']..shuffle()), points: 25),
    _GameQuestion(
      typeIcon: '🔀', typeName: 'Susun Ayat',
      instruction: 'Susun perkataan menjadi ayat yang betul!',
      question: 'Susun: [udang] [beli] [Chan Ho] [pasar] [di]',
      word: '', answer: 'Chan Ho beli udang di pasar.',
      showWord: false, displayEmoji: '🦐',
      choices: (['Chan Ho beli udang di pasar.',
        'Beli udang Chan Ho pasar di.',
        'Di pasar Chan Ho beli udang.',
        'Udang Chan Ho di beli pasar.']..shuffle()), points: 25),
    _GameQuestion(
      typeIcon: '📝', typeName: 'Lengkap Ayat',
      instruction: 'Pilih perkataan yang betul!',
      question: 'Tong _____ itu warna hitam.',
      word: '', answer: 'sampah', showWord: false,
      displayEmoji: '🗑️',
      choices: (['sampah','besar','lama','putih']..shuffle()), points: 20),
    _GameQuestion(
      typeIcon: '📝', typeName: 'Lengkap Ayat',
      instruction: 'Pilih perkataan yang betul!',
      question: 'Haji Rani tanam pokok _____.',
      word: '', answer: 'kelapa', showWord: false,
      displayEmoji: '🥥',
      choices: (['kelapa','kereta','kerusi','pelita']..shuffle()), points: 20),
    _GameQuestion(
      typeIcon: '🎯', typeName: 'Pilih Ayat Betul',
      instruction: 'Pilih ayat yang betul!',
      question: 'Ayat mana yang betul dari segi tatabahasa?',
      word: '', answer: 'Kamal suka bermain piano.', showWord: false,
      displayEmoji: '🎹',
      choices: (['Kamal suka bermain piano.',
        'Piano bermain suka Kamal.',
        'Suka Kamal piano bermain.',
        'Bermain piano Kamal suka.']..shuffle()), points: 25),
    _GameQuestion(
      typeIcon: '🎯', typeName: 'Pilih Ayat Betul',
      instruction: 'Pilih ayat yang betul!',
      question: 'Ayat mana yang betul?',
      word: '', answer: 'Salmah beli belimbing madu.', showWord: false,
      displayEmoji: '🛒',
      choices: (['Salmah beli belimbing madu.',
        'Belimbing Salmah madu beli.',
        'Beli Salmah madu belimbing.',
        'Madu beli Salmah belimbing.']..shuffle()), points: 25),
  ]..shuffle();
}
