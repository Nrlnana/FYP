import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../models/game_state.dart';
import '../widgets/shared_widgets.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});
  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _editMode = false;
  late TextEditingController _nameCtrl;
  String _selectedEmoji = '👦';

  static final _avatars = ['👦','👧','🧒','👶','🐱','🐶','🦊','🐸','🦁','🐼'];

  @override
  void initState() {
    super.initState();
    final game = context.read<GameState>();
    _nameCtrl      = TextEditingController(text: game.playerName);
    _selectedEmoji = game.playerEmoji;
  }

  @override
  void dispose() { _nameCtrl.dispose(); super.dispose(); }

  Future<void> _saveProfile() async {
    await context.read<GameState>().setPlayerName(_nameCtrl.text, _selectedEmoji);
    setState(() => _editMode = false);
  }

  void _confirmReset(BuildContext ctx) {
    showDialog(context: ctx, builder: (_) => AlertDialog(
      backgroundColor: AppColors.navyCard,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      title: const Text('Reset Semua Data?',
        style: TextStyle(color: AppColors.white, fontWeight: FontWeight.bold)),
      content: const Text(
        'Semua kemajuan, XP, dan lencana akan dipadam.\nAdakah anda pasti?',
        style: TextStyle(color: AppColors.muted, fontSize: 13, height: 1.5)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx),
          child: const Text('Batal', style: TextStyle(color: AppColors.muted))),
        ElevatedButton(
          onPressed: () async {
            await ctx.read<GameState>().resetAll();
            if (mounted) {
              Navigator.pop(ctx);
              Navigator.pushNamedAndRemoveUntil(context, '/setup-name', (_) => false);
            }
          },
          style: ElevatedButton.styleFrom(backgroundColor: AppColors.red),
          child: const Text('Reset', style: TextStyle(color: AppColors.white))),
      ],
    ));
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameState>();

    return Scaffold(
      backgroundColor: AppColors.bgDark,
      body: Column(children: [
        // ── Top bar ───────────────────────────────────────────────────────────
        Container(
          decoration: const BoxDecoration(color: AppColors.bgDark),
          padding: EdgeInsets.only(
            top: MediaQuery.of(context).padding.top + 10,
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
            const Text('Profil Saya',
              style: TextStyle(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 18)),
            const Spacer(),
            GestureDetector(
              onTap: () => setState(() {
                _editMode = !_editMode;
                if (!_editMode) {
                  _nameCtrl.text = game.playerName;
                  _selectedEmoji = game.playerEmoji;
                }
              }),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                decoration: BoxDecoration(
                  color: _editMode ? AppColors.red.withOpacity(0.15) : AppColors.gold.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: _editMode ? AppColors.red.withOpacity(0.4) : AppColors.gold.withOpacity(0.4))),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  Icon(_editMode ? Icons.close : Icons.edit_outlined,
                    color: _editMode ? AppColors.red : AppColors.gold, size: 14),
                  const SizedBox(width: 5),
                  Text(_editMode ? 'Batal' : 'Edit',
                    style: TextStyle(
                      color: _editMode ? AppColors.red : AppColors.gold,
                      fontSize: 12, fontWeight: FontWeight.bold)),
                ]),
              ),
            ),
          ]),
        ),

        Expanded(child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
          child: Column(children: [

            // ── Hero kad profil ──────────────────────────────────────────────
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.gold.withOpacity(0.15), AppColors.navy],
                  begin: Alignment.topLeft, end: Alignment.bottomRight),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.gold.withOpacity(0.3))),
              child: Column(children: [
                // Edit mode: pilih avatar
                if (_editMode) ...[
                  const Text('PILIH AVATAR:',
                    style: TextStyle(color: AppColors.gold, fontSize: 11,
                      fontWeight: FontWeight.bold, letterSpacing: 0.5)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8, runSpacing: 8, alignment: WrapAlignment.center,
                    children: _avatars.map((e) {
                      final sel = e == _selectedEmoji;
                      return GestureDetector(
                        onTap: () => setState(() => _selectedEmoji = e),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 50, height: 50,
                          decoration: BoxDecoration(
                            color: sel ? AppColors.gold.withOpacity(0.25) : AppColors.navyCard,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: sel ? AppColors.gold : AppColors.divider,
                              width: sel ? 2.5 : 1)),
                          child: Center(child: Text(e, style: const TextStyle(fontSize: 26))),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 16),
                ],

                // Avatar
                Container(
                  width: 88, height: 88,
                  decoration: BoxDecoration(
                    gradient: RadialGradient(colors: [
                      AppColors.gold.withOpacity(0.3), AppColors.gold.withOpacity(0.05)]),
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.gold.withOpacity(0.6), width: 2.5),
                    boxShadow: [BoxShadow(color: AppColors.gold.withOpacity(0.3), blurRadius: 20)]),
                  child: Center(child: Text(
                    _editMode ? _selectedEmoji : game.playerEmoji,
                    style: const TextStyle(fontSize: 44))),
                ),
                const SizedBox(height: 12),

                // Nama
                if (_editMode) ...[
                  TextField(
                    controller: _nameCtrl,
                    style: const TextStyle(color: AppColors.white, fontSize: 18, fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                    maxLength: 20,
                    decoration: InputDecoration(
                      counterStyle: const TextStyle(color: AppColors.muted),
                      filled: true, fillColor: AppColors.navyCard,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.divider)),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: const BorderSide(color: AppColors.gold, width: 2)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10)),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(width: double.infinity, child: ElevatedButton.icon(
                    onPressed: _saveProfile,
                    icon: const Icon(Icons.save_outlined, size: 16),
                    label: const Text('SIMPAN PROFIL', style: TextStyle(fontWeight: FontWeight.w900)),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.gold, foregroundColor: AppColors.bgDark,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      padding: const EdgeInsets.symmetric(vertical: 12)),
                  )),
                ] else ...[
                  Text(game.playerName,
                    style: const TextStyle(color: AppColors.white,
                      fontWeight: FontWeight.w900, fontSize: 22)),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20)),
                    child: Text('Tahap ${game.appLevel} Pelajar',
                      style: const TextStyle(color: AppColors.gold,
                        fontWeight: FontWeight.bold, fontSize: 12)),
                  ),
                ],
              ]),
            ),
            const SizedBox(height: 16),

            // ── Statistik 3 kotak ────────────────────────────────────────────
            Row(children: [
              _StatCard(icon: '⭐', label: 'XP', value: '${game.xp}', color: AppColors.gold),
              const SizedBox(width: 10),
              _StatCard(icon: '📚', label: 'Aktiviti', value: '${game.activityCount}', color: AppColors.blue),
              const SizedBox(width: 10),
              _StatCard(icon: '🏅', label: 'Lencana', value: '${game.badgeCount}', color: AppColors.purple),
            ]),
            const SizedBox(height: 10),

            // Streak
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AppColors.orange.withOpacity(0.15), AppColors.orange.withOpacity(0.05)]),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.orange.withOpacity(0.35))),
              child: Row(children: [
                Text('🔥', style: const TextStyle(fontSize: 28)),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('${game.streakCount} Jawapan Betul Berturut-turut',
                    style: const TextStyle(color: AppColors.white,
                      fontWeight: FontWeight.bold, fontSize: 14)),
                  const Text('Teruskan momentum kamu!',
                    style: TextStyle(color: AppColors.muted, fontSize: 11)),
                ])),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  decoration: BoxDecoration(
                    color: AppColors.orange.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(10)),
                  child: Text('${game.streakCount}x',
                    style: const TextStyle(color: AppColors.orange,
                      fontWeight: FontWeight.w900, fontSize: 18)),
                ),
              ]),
            ),
            const SizedBox(height: 20),

            // ── Kemajuan setiap tahap ────────────────────────────────────────
            Row(children: [
              const Icon(Icons.bar_chart_rounded, color: AppColors.gold, size: 16),
              const SizedBox(width: 6),
              const Text('KEMAJUAN SETIAP TAHAP:',
                style: TextStyle(color: AppColors.muted, fontSize: 11,
                  fontWeight: FontWeight.bold, letterSpacing: 0.5)),
            ]),
            const SizedBox(height: 12),

            // Progress bars — FIX: guna Dart string interpolation betul
            ...allLevels.map((lvl) {
              final prog = game.progressOf(lvl.level) / 100;
              final pct  = (prog * 100).toInt();
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.navyCard,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: pct >= 100
                        ? lvl.tabColor.withOpacity(0.5)
                        : AppColors.divider)),
                  child: Column(children: [
                    Row(children: [
                      // KP badge
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(
                          color: lvl.tabColor.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6)),
                        child: Text(lvl.kpCode,
                          style: TextStyle(color: lvl.tabColor,
                            fontSize: 9, fontWeight: FontWeight.w900)),
                      ),
                      const SizedBox(width: 8),
                      Expanded(child: Text(lvl.subtitle,
                        style: const TextStyle(color: AppColors.white,
                          fontSize: 12, fontWeight: FontWeight.w600))),
                      if (pct >= 100)
                        const Text('✅', style: TextStyle(fontSize: 14))
                      else
                        Text('$pct%',
                          style: TextStyle(color: lvl.tabColor,
                            fontSize: 12, fontWeight: FontWeight.bold)),
                    ]),
                    const SizedBox(height: 6),
                    XpBar(value: prog, color: lvl.tabColor, height: 6),
                  ]),
                ),
              );
            }),

            const SizedBox(height: 16),

            // ── Nota guru/ibu bapa ───────────────────────────────────────────
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: AppColors.navyCard,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: AppColors.divider)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(8)),
                    child: const Icon(Icons.school_outlined, color: AppColors.gold, size: 16)),
                  const SizedBox(width: 8),
                  const Text('Untuk Ibu Bapa & Guru Pemulihan:',
                    style: TextStyle(color: AppColors.gold,
                      fontWeight: FontWeight.bold, fontSize: 12)),
                ]),
                const SizedBox(height: 8),
                const Text(
                  'LearnSmart direka khas untuk pelajar pemulihan yang menghadapi '
                  'kesukaran membaca dan mengeja Bahasa Melayu. '
                  'Kemajuan dicatatkan secara automatik mengikut Kemahiran Pemulihan (KP) '
                  'dalam MoLIB Pemulihan Khas.',
                  style: TextStyle(color: AppColors.muted, fontSize: 11, height: 1.6)),
              ]),
            ),
            const SizedBox(height: 16),

            // ── Reset ────────────────────────────────────────────────────────
            GestureDetector(
              onTap: () => _confirmReset(context),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 13),
                decoration: BoxDecoration(
                  color: AppColors.red.withOpacity(0.08),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: AppColors.red.withOpacity(0.3))),
                child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                  const Icon(Icons.delete_outline, color: AppColors.red, size: 16),
                  const SizedBox(width: 8),
                  const Text('Reset Semua Kemajuan',
                    style: TextStyle(color: AppColors.red,
                      fontSize: 12, fontWeight: FontWeight.bold)),
                ]),
              ),
            ),
          ]),
        )),
      ]),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String icon, label, value;
  final Color color;
  const _StatCard({required this.icon, required this.label,
    required this.value, required this.color});

  @override
  Widget build(BuildContext context) => Expanded(child: Container(
    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
    decoration: BoxDecoration(
      gradient: LinearGradient(
        colors: [color.withOpacity(0.15), color.withOpacity(0.05)],
        begin: Alignment.topLeft, end: Alignment.bottomRight),
      borderRadius: BorderRadius.circular(14),
      border: Border.all(color: color.withOpacity(0.3))),
    child: Column(children: [
      Text(icon, style: const TextStyle(fontSize: 24)),
      const SizedBox(height: 4),
      Text(value, style: TextStyle(color: color,
        fontWeight: FontWeight.w900, fontSize: 18)),
      Text(label, style: const TextStyle(color: AppColors.muted,
        fontSize: 9, letterSpacing: 0.3)),
    ]),
  ));
}
