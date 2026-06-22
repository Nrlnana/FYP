import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_state.dart';
import '../theme/app_theme.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<double> _fade, _scale;

  @override
  void initState() {
    super.initState();
    _ctrl  = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fade  = CurvedAnimation(parent: _ctrl, curve: Curves.easeOut);
    _scale = Tween(begin: 0.85, end: 1.0).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOut));
    _ctrl.forward();

    // Tunggu data di-load dari SharedPreferences, kemudian tentukan skrin mana
    Future.delayed(const Duration(seconds: 2, milliseconds: 500), () async {
      if (!mounted) return;
      final game = context.read<GameState>();
      // Jika nama belum ditetapkan (kali pertama guna), tunjuk skrin nama
      // Kalau dah ada nama, terus ke home
      if (game.playerName == 'Pelajar') {
        Navigator.pushReplacementNamed(context, '/setup-name');
      } else {
        Navigator.pushReplacementNamed(context, '/home');
      }
    });
  }

  @override
  void dispose() { _ctrl.dispose(); super.dispose(); }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bgDark,
    body: Center(child: FadeTransition(opacity: _fade, child: ScaleTransition(scale: _scale,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 90, height: 90,
          decoration: BoxDecoration(color: AppColors.gold,
            borderRadius: BorderRadius.circular(22),
            boxShadow: [BoxShadow(
              color: AppColors.gold.withOpacity(0.4),
              blurRadius: 24, spreadRadius: 4)]),
          child: const Center(child: Text('📖', style: TextStyle(fontSize: 46)))),
        const SizedBox(height: 20),
        RichText(text: const TextSpan(
          style: TextStyle(fontSize: 36, fontWeight: FontWeight.w900),
          children: [
            TextSpan(text: 'Learn', style: TextStyle(color: AppColors.white)),
            TextSpan(text: 'Smart',  style: TextStyle(color: AppColors.gold)),
          ])),
        const SizedBox(height: 10),
        const Text('Belajar Bahasa Melayu\ndengan cara yang lebih menyeronokkan!',
          textAlign: TextAlign.center,
          style: TextStyle(color: AppColors.muted, fontSize: 14, height: 1.6)),
        const SizedBox(height: 10),
        const Text('Khas untuk Pelajar Pemulihan',
          style: TextStyle(color: AppColors.gold, fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 36),
        Container(width: 40, height: 40,
          decoration: BoxDecoration(
            color: AppColors.gold.withOpacity(0.15), shape: BoxShape.circle,
            border: Border.all(color: AppColors.gold.withOpacity(0.4))),
          child: const Center(child: CircularProgressIndicator(
            strokeWidth: 2, color: AppColors.gold))),
      ]),
    ))),
  );
}
