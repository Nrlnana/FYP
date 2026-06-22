import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/game_state.dart';

class FeedbackScreen extends StatefulWidget {
  const FeedbackScreen({super.key});
  @override
  State<FeedbackScreen> createState() => _FeedbackScreenState();
}

class _FeedbackScreenState extends State<FeedbackScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _scale;
  bool _xpAdded = false;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 600));
    _scale = CurvedAnimation(parent: _ctrl, curve: Curves.elasticOut);
    _ctrl.forward();
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) {
    final args = ModalRoute.of(context)!.settings.arguments as Map;
    final bool correct = args['correct'] as bool;
    final String correctAnswer = args['correctAnswer'] as String;
    final int xpEarned = (args['xpEarned'] as int?) ?? 0;
    final VoidCallback onNext = args['onNext'] as VoidCallback;
    final Color levelColor = (args['levelColor'] as Color?) ?? AppColors.gold;

    if (correct && !_xpAdded) {
      _xpAdded = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => context.read<GameState>().addXp(xpEarned));
    }

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: SafeArea(child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(children: [
          // top close
          Align(alignment: Alignment.centerRight,
            child: IconButton(icon: const Icon(Icons.close, color: AppColors.muted),
              onPressed: onNext)),
          const Spacer(),

          // Result icon
          ScaleTransition(scale: _scale, child: Container(
            width: 100, height: 100,
            decoration: BoxDecoration(
              color: correct ? AppColors.green : AppColors.red,
              shape: BoxShape.circle,
              boxShadow: [BoxShadow(
                color: (correct ? AppColors.green : AppColors.red).withOpacity(0.4),
                blurRadius: 30, spreadRadius: 6)],
            ),
            child: Center(child: Icon(correct ? Icons.check_rounded : Icons.close_rounded,
              color: Colors.white, size: 58)),
          )),
          const SizedBox(height: 20),

          // Feedback text
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.navyCard, borderRadius: BorderRadius.circular(16),
              border: Border.all(color: correct ? AppColors.green.withOpacity(0.3) : AppColors.red.withOpacity(0.3))),
            child: Column(children: [
              Text(correct ? '✅  JAWAPAN TEPAT! BETUL' : '❌  JAWAPAN SALAH',
                style: TextStyle(color: correct ? AppColors.green : AppColors.red,
                  fontWeight: FontWeight.w900, fontSize: 14, letterSpacing: 0.5)),
              const SizedBox(height: 6),
              Text(
                correct
                  ? 'Syabas! Anda memperoleh +$xpEarned XP'
                  : 'Jawapan yang betul: $correctAnswer',
                style: const TextStyle(color: AppColors.white, fontSize: 14),
                textAlign: TextAlign.center,
              ),
            ]),
          ),
          const SizedBox(height: 20),

          // XP chip
          if (correct)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              decoration: BoxDecoration(
                color: AppColors.gold.withOpacity(0.15),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(color: AppColors.gold.withOpacity(0.4))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Text('⭐', style: TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text('+$xpEarned XP', style: const TextStyle(
                  color: AppColors.gold, fontWeight: FontWeight.w900, fontSize: 20)),
              ]),
            ),

          const Spacer(),

          // Continue button
          SizedBox(width: double.infinity, child: ElevatedButton(
            onPressed: onNext,
            style: ElevatedButton.styleFrom(
              backgroundColor: correct ? AppColors.green : AppColors.red,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              padding: const EdgeInsets.symmetric(vertical: 16), elevation: 4),
            child: Text(correct ? 'TERUSKAN  ➜' : 'CUBA LAGI',
              style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15, letterSpacing: 0.5)),
          )),
        ]),
      )),
    );
  }
}
