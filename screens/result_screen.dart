import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/game_state.dart';
import '../widgets/shared_widgets.dart';
import '../services/music_service.dart';

class ResultScreen extends StatefulWidget {
  const ResultScreen({super.key});
  @override
  State<ResultScreen> createState() => _ResultScreenState();
}

class _ResultScreenState extends State<ResultScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  @override
  void initState() { super.initState(); _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 800))..forward(); }
  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  int _stars(int c, int t) { final p = c / t; return p == 1.0 ? 3 : p >= 0.5 ? 2 : 1; }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map;
    final int correct    = args['correct'] as int;
    final int total      = args['total'] as int;
    final int xpEarned   = (args['xpEarned'] as int?) ?? 0;
    final int levelIndex = (args['levelIndex'] as int?) ?? 0;
    final String modRoute = args['moduleRoute'] as String;
    final game = context.watch<GameState>();
    final stars = _stars(correct, total);
    final info  = allLevels[levelIndex];

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(children: [
          // Top status
          Row(children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
              decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(8)),
              child: Text('LV ${game.appLevel}', style: const TextStyle(color: AppColors.bgDark, fontWeight: FontWeight.w900, fontSize: 12))),
            const SizedBox(width: 8),
            const Text('⭐', style: TextStyle(fontSize: 14)),
            const SizedBox(width: 4),
            Text('${game.xp} XP', style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 14)),
          ]),
          const SizedBox(height: 10),
          const Text('# RESULT SCREEN', style: TextStyle(color: AppColors.muted, fontSize: 11, letterSpacing: 0.5)),
          const Spacer(),

          FadeTransition(opacity: _ctrl, child: Column(mainAxisSize: MainAxisSize.min, children: [
            // Title
            Text('Tahniah! 🎉',
              style: const TextStyle(color: AppColors.white, fontSize: 32, fontWeight: FontWeight.w900)),
            const SizedBox(height: 4),
            const Text('Anda telah selesai aktiviti pembelajaran ini!',
              style: TextStyle(color: AppColors.muted, fontSize: 13), textAlign: TextAlign.center),
            const SizedBox(height: 20),

            // Stars
            Row(mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(3, (i) => Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Text(i < stars ? '⭐' : '☆', style: const TextStyle(fontSize: 46))))),
            const SizedBox(height: 20),

            // XP record card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.navyCard, borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.divider)),
              child: Column(children: [
                const Text('REKOD XP AKTIVITI',
                  style: TextStyle(color: AppColors.gold, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                const SizedBox(height: 6),
                Text('+$xpEarned XP',
                  style: const TextStyle(color: AppColors.white, fontSize: 34, fontWeight: FontWeight.w900)),
                const SizedBox(height: 4),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                  const Text('Jumlah Akhir XP',
                    style: TextStyle(color: AppColors.muted, fontSize: 13)),
                  Row(children: [
                    Text('${game.xp} XP',
                      style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 15)),
                    const SizedBox(width: 4),
                    const Text('⭐', style: TextStyle(fontSize: 15)),
                  ]),
                ]),
                const SizedBox(height: 10),
                XpBar(value: correct / total, color: info.tabColor, height: 6),
                const SizedBox(height: 4),
                Text('$correct / $total soalan betul',
                  style: const TextStyle(color: AppColors.muted, fontSize: 11)),
              ]),
            ),
            const SizedBox(height: 14),

            // Badge card
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: info.tabColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: info.tabColor.withOpacity(0.3))),
              child: Column(children: [
                const Text('LENCANA BARU DIPEROLEH!',
                  style: TextStyle(color: AppColors.gold, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                const SizedBox(height: 8),
                Row(children: [
                  Container(width: 42, height: 42,
                    decoration: BoxDecoration(color: info.tabColor.withOpacity(0.2), shape: BoxShape.circle,
                      border: Border.all(color: info.tabColor.withOpacity(0.5))),
                    child: Center(child: Text(info.emoji, style: const TextStyle(fontSize: 20)))),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text('Pendengar Hebat', style: TextStyle(color: info.tabColor, fontWeight: FontWeight.w900, fontSize: 14)),
                    Text('Telah menguasai ${info.title}: ${info.subtitle}',
                      style: const TextStyle(color: AppColors.muted, fontSize: 11)),
                  ])),
                ]),
              ]),
            ),
          ])),

          const Spacer(),

          // Buttons
          Row(children: [
            Expanded(child: OutlinedButton.icon(
              onPressed: () => Navigator.pushReplacementNamed(context, modRoute,
                arguments: {'levelIndex': levelIndex}),
              icon: const Icon(Icons.replay, size: 16),
              label: const Text('Ulangi', style: TextStyle(fontWeight: FontWeight.bold)),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.white,
                side: const BorderSide(color: AppColors.divider, width: 1.5),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14)),
            )),
            const SizedBox(width: 12),
            Expanded(child: ElevatedButton.icon(
              onPressed: () {
                musicService.resume();
                Navigator.pushNamedAndRemoveUntil(context, '/home', (_) => false);
              },
              icon: const Icon(Icons.home_outlined, size: 16),
              label: const Text('Seterusnya', style: TextStyle(fontWeight: FontWeight.bold)),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.green, foregroundColor: AppColors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                padding: const EdgeInsets.symmetric(vertical: 14), elevation: 3),
            )),
          ]),
        ]),
      )),
    );
  }
}