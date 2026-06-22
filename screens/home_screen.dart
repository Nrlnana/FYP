import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/game_state.dart';
import '../widgets/shared_widgets.dart';
import '../services/music_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedTab = 0;
  bool _musicMuted = false;

  @override
  void initState() {
    super.initState();
    // Main muzik latar — tunggu 800ms supaya UI siap render dulu
    Future.delayed(const Duration(milliseconds: 800), () {
      if (mounted) musicService.play();
    });
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _toggleMusic() async {
    final muted = await musicService.toggleMute();
    setState(() => _musicMuted = muted);
  }

  @override
  Widget build(BuildContext context) {
    final game     = context.watch<GameState>();
    final info     = allLevels[_selectedTab];
    final unlocked = game.isLevelUnlocked(info.level);
    final progress = game.progressOf(info.level);

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Column(children: [
        // ── Status bar ────────────────────────────────────────────────────────
        Container(
          color: AppColors.bgDark,
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 6,
            left: 16, right: 16, bottom: 10),
          child: Row(children: [
            Expanded(child: StatusBar(appLevel: game.appLevel, xp: game.xp, showIcons: false)),
            // Butang muzik
            GestureDetector(
              onTap: _toggleMusic,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _musicMuted
                      ? AppColors.navyCard
                      : AppColors.gold.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: _musicMuted
                        ? AppColors.divider
                        : AppColors.gold.withOpacity(0.4)),
                ),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(
                    _musicMuted ? Icons.music_off : Icons.music_note,
                    color: _musicMuted ? AppColors.muted : AppColors.gold,
                    size: 16,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    _musicMuted ? 'OFF' : 'ON',
                    style: TextStyle(
                      color: _musicMuted ? AppColors.muted : AppColors.gold,
                      fontSize: 10, fontWeight: FontWeight.bold),
                  ),
                ]),
              ),
            ),
          ]),
        ),

        // ── Header card profil ────────────────────────────────────────────────
        Container(
          margin: const EdgeInsets.symmetric(horizontal: 14),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: AppColors.navyCard,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.divider)),
          child: Row(children: [
            GestureDetector(
              onTap: () => Navigator.pushNamed(context, '/profile'),
              child: Container(width: 46, height: 46,
                decoration: BoxDecoration(
                  color: AppColors.gold.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.gold.withOpacity(0.4))),
                child: Center(child: Text(game.playerEmoji,
                  style: const TextStyle(fontSize: 24)))),
            ),
            const SizedBox(width: 12),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(game.playerName,
                style: const TextStyle(color: AppColors.white,
                  fontWeight: FontWeight.w900, fontSize: 15)),
              Row(children: [
                const Icon(Icons.star, color: AppColors.gold, size: 14),
                const SizedBox(width: 3),
                Text('Tahap ${game.appLevel}',
                  style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                if (game.streakCount > 1) ...[
                  const SizedBox(width: 8),
                  Text('🔥 ${game.streakCount} streak',
                    style: const TextStyle(color: AppColors.orange, fontSize: 11)),
                ],
              ]),
            ])),
            Column(crossAxisAlignment: CrossAxisAlignment.end, children: [
              const Text('MUTIARA',
                style: TextStyle(color: AppColors.gold, fontSize: 10,
                  fontWeight: FontWeight.bold)),
              Text('${game.xp} XP',
                style: const TextStyle(color: AppColors.gold,
                  fontWeight: FontWeight.w900, fontSize: 16)),
            ]),
          ]),
        ),
        const SizedBox(height: 10),

        // ── Progress bar tahap ────────────────────────────────────────────────
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
            Text('KEMAJUAN ${info.kpCode} — TAHAP ${_selectedTab + 1}',
              style: const TextStyle(color: AppColors.muted, fontSize: 11,
                fontWeight: FontWeight.bold, letterSpacing: 0.5)),
            Text('$progress% Selesai',
              style: TextStyle(color: info.tabColor, fontSize: 11,
                fontWeight: FontWeight.bold)),
          ]),
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: XpBar(value: progress / 100, color: info.tabColor, height: 7)),
        const SizedBox(height: 10),

        // ── Tab row (10 tahap — scrollable, no overflow) ──────────────────────
        SizedBox(
          height: 74,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            itemCount: allLevels.length,
            itemBuilder: (_, i) {
              final lvl      = allLevels[i];
              final isActive = _selectedTab == i;
              final isUnlk   = game.isLevelUnlocked(lvl.level);
              final lvlProg  = game.progressOf(lvl.level);
              return GestureDetector(
                onTap: () => setState(() => _selectedTab = i),
                child: Container(
                  width: 66,
                  margin: const EdgeInsets.only(right: 6, bottom: 2),
                  padding: const EdgeInsets.symmetric(vertical: 5, horizontal: 3),
                  decoration: BoxDecoration(
                    color: isActive ? lvl.tabColor : AppColors.navyCard,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: isActive ? lvl.tabColor : AppColors.divider,
                      width: isActive ? 2 : 1)),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                    Text(isUnlk ? (lvlProg >= 100 ? '✅' : lvl.emoji) : '🔒',
                      style: const TextStyle(fontSize: 16)),
                    const SizedBox(height: 2),
                    Text(lvl.kpCode,
                      style: TextStyle(
                        color: isActive ? AppColors.bgDark : AppColors.muted,
                        fontWeight: isActive ? FontWeight.w900 : FontWeight.normal,
                        fontSize: 10),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.clip,
                      maxLines: 1),
                    Text(lvl.subtitle,
                      style: TextStyle(
                        color: isActive ? AppColors.bgDark.withOpacity(0.8) : AppColors.divider,
                        fontSize: 7),
                      textAlign: TextAlign.center,
                      overflow: TextOverflow.clip,
                      maxLines: 1),
                  ]),
                ),
              );
            },
          ),
        ),
        const SizedBox(height: 10),

        // ── Kandungan utama ────────────────────────────────────────────────────
        Expanded(child: unlocked
          ? _LevelContent(
              info: info,
              onModuleTap: (route) {
                musicService.pause(); // Jeda muzik semasa aktiviti
                Navigator.pushNamed(
                  context, route, arguments: {'levelIndex': _selectedTab});
              })
          : _LockedLevel(info: info),
        ),

        // ── Bottom nav ─────────────────────────────────────────────────────────
        Container(
          decoration: const BoxDecoration(
            color: AppColors.navyCard,
            border: Border(top: BorderSide(color: AppColors.divider))),
          child: Row(children: [
            Expanded(child: _NavBtn(
              icon: Icons.emoji_events_outlined, label: 'Lencana Saya',
              onTap: () => Navigator.pushNamed(context, '/badges'))),
            Expanded(child: _NavBtn(
              icon: Icons.person_outline, label: 'Profil Saya',
              onTap: () => Navigator.pushNamed(context, '/profile'))),
          ]),
        ),
      ]),
    );
  }
}

// ── Kandungan tahap dengan tutorial ──────────────────────────────────────────
class _LevelContent extends StatefulWidget {
  final LevelInfo info;
  final Function(String) onModuleTap;
  const _LevelContent({required this.info, required this.onModuleTap});
  @override
  State<_LevelContent> createState() => _LevelContentState();
}

class _LevelContentState extends State<_LevelContent> {
  bool _showTutorial = false;

  @override
  Widget build(BuildContext context) {
    final tutorial = levelTutorial[widget.info.level];
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

        // ── Panel fokus + butang tutorial ─────────────────────────────────
        Container(
          width: double.infinity, padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: widget.info.tabColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: widget.info.tabColor.withOpacity(0.3))),
          child: Row(children: [
            Text(widget.info.emoji, style: const TextStyle(fontSize: 22)),
            const SizedBox(width: 10),
            Expanded(child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min, children: [
              Text(widget.info.focusLabel,
                style: TextStyle(color: widget.info.tabColor,
                  fontWeight: FontWeight.w900, fontSize: 11, letterSpacing: 0.5)),
              const SizedBox(height: 2),
              Text(widget.info.focusDesc,
                style: const TextStyle(color: AppColors.muted, fontSize: 12)),
            ])),
            // Butang tutorial
            GestureDetector(
              onTap: () => setState(() => _showTutorial = !_showTutorial),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                decoration: BoxDecoration(
                  color: _showTutorial
                      ? widget.info.tabColor
                      : widget.info.tabColor.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: widget.info.tabColor.withOpacity(0.5))),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Icon(
                    _showTutorial ? Icons.close : Icons.school_outlined,
                    color: _showTutorial ? Colors.white : widget.info.tabColor,
                    size: 16),
                  const SizedBox(height: 2),
                  Text(
                    _showTutorial ? 'TUTUP' : 'BELAJAR',
                    style: TextStyle(
                      color: _showTutorial ? Colors.white : widget.info.tabColor,
                      fontSize: 9, fontWeight: FontWeight.w900)),
                ]),
              ),
            ),
          ]),
        ),

        // ── Panel tutorial (boleh buka/tutup) ─────────────────────────────
        if (_showTutorial && tutorial != null) ...[
          const SizedBox(height: 8),
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: AppColors.navyCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: widget.info.tabColor.withOpacity(0.4))),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // Header tutorial
              Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: widget.info.tabColor.withOpacity(0.15),
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(13))),
                child: Row(children: [
                  const Text('📘', style: TextStyle(fontSize: 16)),
                  const SizedBox(width: 8),
                  Expanded(child: Text(
                    tutorial['title'] as String,
                    style: TextStyle(
                      color: widget.info.tabColor,
                      fontWeight: FontWeight.w900, fontSize: 12),
                  )),
                ]),
              ),
              // Langkah-langkah
              Padding(
                padding: const EdgeInsets.all(12),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                  ...(tutorial['steps'] as List<String>).map((step) =>
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Text(step,
                        style: const TextStyle(
                          color: AppColors.white, fontSize: 12.5, height: 1.5)),
                    )),
                  const SizedBox(height: 4),
                  // Tip kotak
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppColors.gold.withOpacity(0.3))),
                    child: Text(
                      tutorial['tip'] as String,
                      style: const TextStyle(
                        color: AppColors.gold, fontSize: 12, fontStyle: FontStyle.italic)),
                  ),
                ]),
              ),
            ]),
          ),
        ],
        const SizedBox(height: 12),

        // ── Kad modul ──────────────────────────────────────────────────────
        _ModuleCard(
          emoji: '🖼️', title: 'Padankan Gambar',
          subtitle: 'Padankan gambar dengan perkataan yang betul.',
          color: const Color(0xFF4CAF50),
          onTap: () => widget.onModuleTap('/image-match'),
        ),
        const SizedBox(height: 10),
        _ModuleCard(
          emoji: '🔊', title: 'Kuiz Audio',
          subtitle: 'Dengar bunyi dan pilih ejaan yang betul.',
          color: const Color(0xFF7C4DFF),
          onTap: () => widget.onModuleTap('/audio-quiz'),
        ),
        const SizedBox(height: 10),
        _ModuleCard(
          emoji: '✏️', title: 'Aktiviti Mengeja',
          subtitle: 'Susun kad huruf untuk eja perkataan.',
          color: const Color(0xFFFF9800),
          onTap: () => widget.onModuleTap('/spelling'),
        ),
        const SizedBox(height: 10),

        // ── Butang Penilaian KP ────────────────────────────────────────────
        GestureDetector(
          onTap: () => widget.onModuleTap('/kp-game'),
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: [widget.info.tabColor.withOpacity(0.25), widget.info.tabColor.withOpacity(0.08)],
                begin: Alignment.topLeft, end: Alignment.bottomRight),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: widget.info.tabColor.withOpacity(0.6), width: 2),
              boxShadow: [BoxShadow(color: widget.info.tabColor.withOpacity(0.2), blurRadius: 12)]),
            child: Row(children: [
              Container(width: 48, height: 48,
                decoration: BoxDecoration(
                  color: widget.info.tabColor.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(12)),
                child: const Center(child: Text('🎮', style: TextStyle(fontSize: 26)))),
              const SizedBox(width: 12),
              Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Text('PENILAIAN ${widget.info.kpCode}',
                    style: TextStyle(color: widget.info.tabColor,
                      fontWeight: FontWeight.w900, fontSize: 13, letterSpacing: 0.5)),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(8)),
                    child: const Text('MESTI CUBA!',
                      style: TextStyle(color: AppColors.gold, fontSize: 8, fontWeight: FontWeight.bold))),
                ]),
                const SizedBox(height: 2),
                const Text('Uji penguasaan kamu melalui game interaktif!',
                  style: TextStyle(color: AppColors.muted, fontSize: 11)),
                const SizedBox(height: 4),
                Row(children: [
                  _badge('❤️ 3 Nyawa'), const SizedBox(width: 6),
                  _badge('🎯 SAGA→WIRA→WAJA'), const SizedBox(width: 6),
                  _badge('⭐ XP Reward'),
                ]),
              ])),
              Icon(Icons.play_circle_filled_rounded,
                color: widget.info.tabColor, size: 32),
            ]),
          ),
        ),
        const SizedBox(height: 14),

        // ── Contoh perkataan ───────────────────────────────────────────────
        const Text('CONTOH PERKATAAN TAHAP INI:',
          style: TextStyle(color: AppColors.muted, fontSize: 10,
            fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        const SizedBox(height: 8),
        _WordPreview(info: widget.info),
        const SizedBox(height: 16),
      ]),
    );
  }
}

class _WordPreview extends StatelessWidget {
  final LevelInfo info;
  const _WordPreview({required this.info});

  @override
  Widget build(BuildContext context) {
    final words = (allWords[info.level] ?? []).take(8).toList();
    return Wrap(
      spacing: 6, runSpacing: 6,
      children: words.map((w) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: info.tabColor.withOpacity(0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: info.tabColor.withOpacity(0.2))),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Text(emojiFor(w), style: const TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text(w, style: TextStyle(
            color: info.tabColor, fontWeight: FontWeight.bold, fontSize: 12)),
        ]),
      )).toList(),
    );
  }
}

Widget _badge(String label) => Container(
  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
  decoration: BoxDecoration(
    color: AppColors.navyCard, borderRadius: BorderRadius.circular(6),
    border: Border.all(color: AppColors.divider)),
  child: Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 8)));

class _ModuleCard extends StatelessWidget {
  final String emoji, title, subtitle;
  final Color color;
  final VoidCallback onTap;
  const _ModuleCard({
    required this.emoji, required this.title,
    required this.subtitle, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withOpacity(0.3))),
      child: Row(children: [
        Container(width: 44, height: 44,
          decoration: BoxDecoration(
            color: color.withOpacity(0.2),
            borderRadius: BorderRadius.circular(12)),
          child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22)))),
        const SizedBox(width: 12),
        Expanded(child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, children: [
          Text(title,
            style: const TextStyle(color: AppColors.white,
              fontWeight: FontWeight.w900, fontSize: 14)),
          const SizedBox(height: 2),
          Text(subtitle,
            style: const TextStyle(color: AppColors.muted, fontSize: 11)),
        ])),
        Icon(Icons.chevron_right, color: color, size: 22),
      ]),
    ),
  );
}

class _LockedLevel extends StatelessWidget {
  final LevelInfo info;
  const _LockedLevel({required this.info});

  @override
  Widget build(BuildContext context) => Center(child: Column(
    mainAxisAlignment: MainAxisAlignment.center, children: [
    const Text('🔒', style: TextStyle(fontSize: 56)),
    const SizedBox(height: 12),
    Text('${info.title} Terkunci',
      style: const TextStyle(color: AppColors.white,
        fontWeight: FontWeight.bold, fontSize: 18)),
    const SizedBox(height: 6),
    const Text('Selesaikan tahap sebelumnya\nuntuk membuka tahap ini.',
      textAlign: TextAlign.center,
      style: TextStyle(color: AppColors.muted, fontSize: 13)),
  ]));
}

class _NavBtn extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  const _NavBtn({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) => InkWell(onTap: onTap,
    child: Padding(padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Icon(icon, color: AppColors.muted, size: 22),
        const SizedBox(height: 3),
        Text(label, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
      ])));
}
