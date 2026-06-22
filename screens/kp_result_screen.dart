import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/game_state.dart';
import '../services/audio_service.dart';
import '../services/music_service.dart';

class KpResultScreen extends StatefulWidget {
  const KpResultScreen({super.key});
  @override
  State<KpResultScreen> createState() => _KpResultScreenState();
}

class _KpResultScreenState extends State<KpResultScreen>
    with TickerProviderStateMixin {
  late AnimationController _scaleCtrl, _slideCtrl;
  late Animation<double> _scaleAnim, _slideAnim;
  bool _xpAdded = false;

  @override
  void initState() {
    super.initState();
    _scaleCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 700));
    _slideCtrl = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 500));
    _scaleAnim = CurvedAnimation(parent: _scaleCtrl, curve: Curves.elasticOut);
    _slideAnim = CurvedAnimation(parent: _slideCtrl, curve: Curves.easeOut);
    _scaleCtrl.forward();
    Future.delayed(const Duration(milliseconds: 300), () => _slideCtrl.forward());
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_xpAdded) {
      _xpAdded = true;
      final args = ModalRoute.of(context)!.settings.arguments as Map;
      final score = args['score'] as int;
      final mastered = args['mastered'] as bool? ?? false;
      if (score > 0) {
        Future.microtask(() {
          context.read<GameState>().addXp(score);
          if (mastered) {
            final levelIndex = args['levelIndex'] as int;
            context.read<GameState>().updateLevelProgress(levelIndex + 1, 40);
          }
        });
      }
      // Audio keputusan
      Future.delayed(const Duration(milliseconds: 800), () {
        final pct = args['pct'] as int;
        if (mastered) {
          audioService.speakResult(10, 10); // "Syabas! Semua betul!"
        } else {
          audioService.speakResult(pct ~/ 10, 10);
        }
      });
    }
  }

  @override
  void dispose() {
    _scaleCtrl.dispose();
    _slideCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final args   = ModalRoute.of(context)!.settings.arguments as Map;
    final score  = args['score'] as int;
    final maxScore = args['maxScore'] as int;
    final pct    = args['pct'] as int;
    final mastered = args['mastered'] as bool? ?? false;
    final bestStreak = args['bestStreak'] as int? ?? 0;
    final results = args['results'] as List<bool>? ?? [];
    final levelIndex = args['levelIndex'] as int;
    final kpCode = args['kpCode'] as String;
    final kpTitle = args['kpTitle'] as String;
    final gameOver = args['gameOver'] as bool? ?? false;
    final level  = allLevels[levelIndex];

    // Tentukan tahap pencapaian
    final String grade;
    final String gradeEmoji;
    final Color gradeColor;
    final String gradeLabel;
    if (gameOver) {
      grade = 'CUBA LAGI'; gradeEmoji = '💪';
      gradeColor = AppColors.red; gradeLabel = 'Jangan putus asa!';
    } else if (pct >= 90) {
      grade = 'CEMERLANG'; gradeEmoji = '🌟';
      gradeColor = const Color(0xFFFFD700); gradeLabel = 'WAJA — Sangat Mahir!';
    } else if (pct >= 70) {
      grade = 'BAIK'; gradeEmoji = '🏆';
      gradeColor = AppColors.green; gradeLabel = 'WIRA — Sudah Mahir!';
    } else if (pct >= 50) {
      grade = 'SEDERHANA'; gradeEmoji = '👍';
      gradeColor = AppColors.orange; gradeLabel = 'SAGA — Perlu Latihan Lagi';
    } else {
      grade = 'PERLU USAHA'; gradeEmoji = '📚';
      gradeColor = AppColors.red; gradeLabel = 'Ulang Latihan';
    }

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(child: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(children: [

          // ── Emoji animasi ────────────────────────────────────────────────
          ScaleTransition(
            scale: _scaleAnim,
            child: Text(gameOver ? '💔' : gradeEmoji,
              style: const TextStyle(fontSize: 80)),
          ),
          const SizedBox(height: 12),

          // ── Tajuk keputusan ──────────────────────────────────────────────
          Text(gameOver ? 'NYAWA HABIS!' : grade,
            style: TextStyle(color: gradeColor, fontSize: 26,
              fontWeight: FontWeight.w900, letterSpacing: 1)),
          const SizedBox(height: 4),
          Text(gradeLabel,
            style: const TextStyle(color: AppColors.muted, fontSize: 13)),
          const SizedBox(height: 20),

          // ── Kad skor utama ──────────────────────────────────────────────
          SlideTransition(
            position: Tween<Offset>(begin: const Offset(0, 0.3), end: Offset.zero)
                .animate(_slideAnim),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [level.tabColor.withOpacity(0.2), level.tabColor.withOpacity(0.05)]),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: level.tabColor.withOpacity(0.4))),
              child: Column(children: [
                // KP badge
                Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
                    decoration: BoxDecoration(
                      color: level.tabColor.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20)),
                    child: Text('$kpCode — $kpTitle',
                      style: TextStyle(color: level.tabColor,
                        fontWeight: FontWeight.w900, fontSize: 13)),
                  ),
                ]),
                const SizedBox(height: 16),

                // Skor bulatan
                Container(
                  width: 110, height: 110,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: gradeColor.withOpacity(0.15),
                    border: Border.all(color: gradeColor, width: 3),
                    boxShadow: [BoxShadow(color: gradeColor.withOpacity(0.3),
                      blurRadius: 20)]),
                  child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('$pct%', style: TextStyle(color: gradeColor,
                      fontSize: 28, fontWeight: FontWeight.w900)),
                    Text('$score/$maxScore XP',
                      style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                  ]),
                ),
                const SizedBox(height: 16),

                // Statistik 3 kotak
                Row(children: [
                  _StatBox(icon: '✅', label: 'Betul',
                    value: '${results.where((r) => r).length}',
                    color: AppColors.green),
                  const SizedBox(width: 8),
                  _StatBox(icon: '❌', label: 'Salah',
                    value: '${results.where((r) => !r).length}',
                    color: AppColors.red),
                  const SizedBox(width: 8),
                  _StatBox(icon: '🔥', label: 'Streak',
                    value: '$bestStreak',
                    color: AppColors.orange),
                ]),
              ]),
            ),
          ),
          const SizedBox(height: 16),

          // ── Tahap pencapaian MoLIB ────────────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: AppColors.navyCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: AppColors.divider)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const Text('TAHAP KECERDASAN (MoLIB):',
                style: TextStyle(color: AppColors.muted, fontSize: 10,
                  fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              const SizedBox(height: 10),
              _MolibLevel(label: 'SAGA', desc: 'Asas (50-69%)',
                active: pct >= 50 && pct < 70, achieved: pct >= 50,
                color: AppColors.green),
              const SizedBox(height: 6),
              _MolibLevel(label: 'WIRA', desc: 'Sederhana (70-89%)',
                active: pct >= 70 && pct < 90, achieved: pct >= 70,
                color: AppColors.blue),
              const SizedBox(height: 6),
              _MolibLevel(label: 'WAJA', desc: 'Tinggi (90-100%)',
                active: pct >= 90, achieved: pct >= 90,
                color: const Color(0xFFFFD700)),
            ]),
          ),
          const SizedBox(height: 16),

          // ── Rekod soalan ───────────────────────────────────────────────
          if (results.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.navyCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.divider)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                const Text('REKOD SOALAN:',
                  style: TextStyle(color: AppColors.muted, fontSize: 10,
                    fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                const SizedBox(height: 10),
                Wrap(spacing: 6, runSpacing: 6,
                  children: List.generate(results.length, (i) => Container(
                    width: 36, height: 36,
                    decoration: BoxDecoration(
                      color: results[i]
                          ? AppColors.green.withOpacity(0.15)
                          : AppColors.red.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: results[i] ? AppColors.green : AppColors.red)),
                    child: Center(child: Text(
                      results[i] ? '✓' : '✗',
                      style: TextStyle(
                        color: results[i] ? AppColors.green : AppColors.red,
                        fontWeight: FontWeight.bold, fontSize: 16))),
                  )),
                ),
              ]),
            ),
            const SizedBox(height: 16),
          ],

          // ── Mesej motivasi ─────────────────────────────────────────────
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(colors: [
                mastered ? AppColors.green.withOpacity(0.1) : AppColors.orange.withOpacity(0.1),
                AppColors.bgDark,
              ]),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: mastered ? AppColors.green.withOpacity(0.3) : AppColors.orange.withOpacity(0.3))),
            child: Row(children: [
              Text(mastered ? '🎉' : '💪', style: const TextStyle(fontSize: 28)),
              const SizedBox(width: 12),
              Expanded(child: Text(
                mastered
                    ? 'Tahniah! Kamu telah menguasai $kpTitle! Kemajuan tahap dikemas kini!'
                    : 'Kamu perlu skor 80% untuk menguasai $kpCode. Cuba lagi ya!',
                style: TextStyle(
                  color: mastered ? AppColors.green : AppColors.orange,
                  fontSize: 12, height: 1.5, fontWeight: FontWeight.w600))),
            ]),
          ),
          const SizedBox(height: 20),

          // ── Butang tindakan ────────────────────────────────────────────
          SizedBox(width: double.infinity, height: 52,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.replay_rounded, size: 18),
              label: const Text('CUBA LAGI', style: TextStyle(
                fontWeight: FontWeight.w900, fontSize: 15)),
              style: ElevatedButton.styleFrom(
                backgroundColor: level.tabColor,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14)),
                elevation: 4,
                shadowColor: level.tabColor.withOpacity(0.5)),
              onPressed: () {
                audioService.stop();
                Navigator.pushReplacementNamed(context, '/kp-game',
                  arguments: {'levelIndex': levelIndex});
              },
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, height: 48,
            child: OutlinedButton.icon(
              icon: const Icon(Icons.home_rounded, size: 18),
              label: const Text('KEMBALI KE MENU', style: TextStyle(
                fontWeight: FontWeight.bold, fontSize: 14)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.white,
                side: const BorderSide(color: AppColors.divider),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14))),
              onPressed: () {
                audioService.stop();
                musicService.resume();
                Navigator.pushNamedAndRemoveUntil(
                  context, '/home', (_) => false);
              },
            ),
          ),
        ]),
      )),
    );
  }
}

class _StatBox extends StatelessWidget {
  final String icon, label, value;
  final Color color;
  const _StatBox({required this.icon, required this.label,
    required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 10),
    decoration: BoxDecoration(
      color: color.withOpacity(0.1),
      borderRadius: BorderRadius.circular(12),
      border: Border.all(color: color.withOpacity(0.3))),
    child: Column(children: [
      Text(icon, style: const TextStyle(fontSize: 20)),
      const SizedBox(height: 4),
      Text(value, style: TextStyle(color: color,
        fontWeight: FontWeight.w900, fontSize: 18)),
      Text(label, style: const TextStyle(color: AppColors.muted,
        fontSize: 9, letterSpacing: 0.3)),
    ]),
  ));
}

class _MolibLevel extends StatelessWidget {
  final String label, desc;
  final bool active, achieved;
  final Color color;
  const _MolibLevel({required this.label, required this.desc,
    required this.active, required this.achieved, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
    decoration: BoxDecoration(
      color: active ? color.withOpacity(0.15) : AppColors.bgDark,
      borderRadius: BorderRadius.circular(10),
      border: Border.all(
        color: active ? color : AppColors.divider,
        width: active ? 2 : 1)),
    child: Row(children: [
      Text(achieved ? '✅' : '⬜', style: const TextStyle(fontSize: 16)),
      const SizedBox(width: 10),
      Text(label, style: TextStyle(
        color: active ? color : AppColors.muted,
        fontWeight: FontWeight.w900, fontSize: 13)),
      const SizedBox(width: 8),
      Text(desc, style: TextStyle(
        color: active ? color.withOpacity(0.8) : AppColors.muted,
        fontSize: 11)),
      const Spacer(),
      if (active) Icon(Icons.star_rounded, color: color, size: 18),
    ]),
  );
}
