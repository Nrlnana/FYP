import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/game_state.dart';

class BadgesScreen extends StatelessWidget {
  const BadgesScreen({super.key});

  // Nama badge MESTI sama dengan allLevels[i].subtitle dalam game_state.dart
  // supaya unlockedBadges.contains(b.name) berfungsi
  static final _allBadges = [
    _B('Huruf Vokal',       '🔤', Color(0xFFFFC107), 'KP1',  'Mengenal huruf vokal a, e, i, o, u'),
    _B('Huruf Konsonan',    '🅰️', Color(0xFF7C4DFF), 'KP2',  'Mengenal 21 huruf kecil konsonan BM'),
    _B('Suku Kata KV',      '🔡', Color(0xFF4CAF50), 'KP4',  'Membatang suku kata terbuka'),
    _B('Perkataan KV+KV',   '📖', Color(0xFF2196F3), 'KP5',  'buku, jari, roti, mata, kuda, topi'),
    _B('Perkataan V+KV',    '🌟', Color(0xFFFF5722), 'KP6',  'ubi, ibu, api, alu, ikan, itik'),
    _B('Suku Kata KVK',     '💡', Color(0xFF009688), 'KP9',  'ketam, gajah, botol, kasut'),
    _B('Perkataan KV+KVK',  '🏅', Color(0xFFE91E63), 'KP11', 'katak, kotak, belon, kasut, sikat'),
    _B('Perkataan KVK+KVK', '🔱', Color(0xFF795548), 'KP13', 'rumput, coklat, cermin, sampan'),
    _B('KV+KV+KV',          '🏆', Color(0xFF673AB7), 'KP7',  'kereta, kelapa, pelita, menara'),
    _B('Perkataan KV+KVKK', '🎓', Color(0xFF00BCD4), 'KP18', 'payung, kucing, pisang, jagung'),
    _B('Ayat Mudah',        '📚', Color(0xFFFF9800), 'KP31', 'Adik suka roti kaya. Tahniah!'),
  ];

  @override
  Widget build(BuildContext context) {
    final game   = context.watch<GameState>();
    final earned = _allBadges.where((b) => game.unlockedBadges.contains(b.name)).length;

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Column(children: [

        // ── Header ─────────────────────────────────────────────────────────
        Container(
          color: AppColors.bgDark,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 12,
            left: 16, right: 16, bottom: 14),
          child: Row(children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.navyCard,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: AppColors.divider)),
                child: const Icon(Icons.arrow_back, color: AppColors.white, size: 18)),
            ),
            const SizedBox(width: 12),
            const Text('Lencana Saya',
              style: TextStyle(color: AppColors.white,
                fontWeight: FontWeight.bold, fontSize: 18)),
            const Spacer(),
            // Kiraan lencana
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.gold.withOpacity(0.15),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: AppColors.gold.withOpacity(0.3))),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                const Text('🏅', style: TextStyle(fontSize: 14)),
                const SizedBox(width: 6),
                Text('$earned / ${_allBadges.length}',
                  style: const TextStyle(color: AppColors.gold,
                    fontWeight: FontWeight.bold, fontSize: 13)),
              ]),
            ),
          ]),
        ),

        // ── Bar kemajuan keseluruhan ────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              const Text('KEMAJUAN KOLEKSI LENCANA',
                style: TextStyle(color: AppColors.muted, fontSize: 10,
                  fontWeight: FontWeight.bold, letterSpacing: 0.5)),
              Text('$earned / ${_allBadges.length} diperoleh',
                style: const TextStyle(color: AppColors.gold,
                  fontSize: 11, fontWeight: FontWeight.bold)),
            ]),
            const SizedBox(height: 6),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: earned / _allBadges.length,
                minHeight: 10,
                backgroundColor: AppColors.divider,
                valueColor: const AlwaysStoppedAnimation(AppColors.gold)),
            ),
          ]),
        ),

        // ── Grid lencana ───────────────────────────────────────────────────
        Expanded(child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.82,
            children: _allBadges.map((b) {
              final unlocked = game.unlockedBadges.contains(b.name);
              // Semak progress tahap berkenaan
              final levelIdx = _allBadges.indexOf(b);
              final prog = game.progressOf(levelIdx + 1);
              return _BadgeCard(badge: b, unlocked: unlocked, progress: prog);
            }).toList(),
          ),
        )),

        // ── Footer motivasi ───────────────────────────────────────────────
        Container(
          padding: const EdgeInsets.all(14),
          margin: const EdgeInsets.fromLTRB(14, 8, 14, 14),
          decoration: BoxDecoration(
            color: AppColors.navyCard,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: AppColors.divider)),
          child: Row(children: [
            const Text('🎯', style: TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Expanded(child: Text(
              earned == _allBadges.length
                  ? 'Tahniah! Kamu telah mengumpul semua lencana! Kamu seorang Juara Pemulihan! 🎉'
                  : 'Teruskan belajar dan kumpul semua ${_allBadges.length} lencana KP untuk menjadi Juara Pemulihan!',
              style: TextStyle(
                color: earned == _allBadges.length ? AppColors.gold : AppColors.muted,
                fontSize: 11, height: 1.4))),
          ]),
        ),
      ]),
    );
  }
}

// ── Kad Lencana ────────────────────────────────────────────────────────────────
class _BadgeCard extends StatelessWidget {
  final _B badge;
  final bool unlocked;
  final int progress;
  const _BadgeCard({required this.badge, required this.unlocked,
    required this.progress});

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: unlocked ? 1.0 : 0.45,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.navyCard,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: unlocked ? badge.color.withOpacity(0.55) : AppColors.divider,
            width: unlocked ? 2 : 1),
          boxShadow: unlocked ? [
            BoxShadow(color: badge.color.withOpacity(0.2),
              blurRadius: 14, offset: const Offset(0, 3))
          ] : [],
        ),
        child: Column(children: [

          // ── Bahagian atas — ikon lencana ───────────────────────────────
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 14),
            decoration: BoxDecoration(
              color: badge.color.withOpacity(unlocked ? 0.15 : 0.05),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(15))),
            child: Column(children: [
              // Badge KP
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badge.color.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(8)),
                child: Text(badge.kpCode,
                  style: TextStyle(color: badge.color,
                    fontSize: 9, fontWeight: FontWeight.w900)),
              ),
              const SizedBox(height: 8),
              // Emoji lencana
              Text(unlocked ? badge.emoji : '🔒',
                style: const TextStyle(fontSize: 36)),
            ]),
          ),

          // ── Bahagian bawah — maklumat ──────────────────────────────────
          Expanded(child: Padding(
            padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
              // Nama lencana
              Text(badge.name,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 12,
                  color: unlocked ? AppColors.white : AppColors.muted),
                maxLines: 1, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 3),
              // Deskripsi
              Text(badge.desc,
                textAlign: TextAlign.center,
                style: const TextStyle(fontSize: 9, color: AppColors.muted),
                maxLines: 2, overflow: TextOverflow.ellipsis),
              const SizedBox(height: 6),
              // Progress bar atau status
              if (unlocked) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.green.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppColors.green.withOpacity(0.3))),
                  child: const Row(mainAxisSize: MainAxisSize.min, children: [
                    Icon(Icons.verified, color: AppColors.green, size: 12),
                    SizedBox(width: 4),
                    Text('DIPEROLEH',
                      style: TextStyle(color: AppColors.green,
                        fontSize: 9, fontWeight: FontWeight.bold)),
                  ]),
                ),
              ] else ...[
                // Progress bar menuju lencana
                Column(children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: (progress / 100).clamp(0.0, 1.0),
                      minHeight: 5,
                      backgroundColor: AppColors.divider,
                      valueColor: AlwaysStoppedAnimation(badge.color.withOpacity(0.6))),
                  ),
                  const SizedBox(height: 3),
                  Text('$progress%',
                    style: TextStyle(color: badge.color.withOpacity(0.7),
                      fontSize: 9, fontWeight: FontWeight.bold)),
                ]),
              ],
            ]),
          )),
        ]),
      ),
    );
  }
}

class _B {
  final String name, emoji, kpCode, desc;
  final Color color;
  const _B(this.name, this.emoji, this.color, this.kpCode, this.desc);
}
