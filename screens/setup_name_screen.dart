import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/game_state.dart';
import '../theme/app_theme.dart';

// Skrin persediaan nama — hanya dipaparkan sekali sahaja pada kali pertama
// TIADA login/password diperlukan — sesuai untuk pelajar pemulihan
class SetupNameScreen extends StatefulWidget {
  const SetupNameScreen({super.key});
  @override
  State<SetupNameScreen> createState() => _SetupNameScreenState();
}

class _SetupNameScreenState extends State<SetupNameScreen> {
  final _nameCtrl = TextEditingController();
  String _selectedEmoji = '👦';
  bool _saving = false;

  static final _avatars = ['👦','👧','🧒','👶','🐱','🐶','🦊','🐸','🦁','🐼'];

  @override
  void dispose() { _nameCtrl.dispose(); super.dispose(); }

  Future<void> _proceed() async {
    final name = _nameCtrl.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Sila masukkan nama anda'),
          backgroundColor: AppColors.red));
      return;
    }
    setState(() => _saving = true);
    await context.read<GameState>().setPlayerName(name, _selectedEmoji);
    if (mounted) Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: AppColors.bgDark,
    body: SafeArea(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(crossAxisAlignment: CrossAxisAlignment.center, children: [
        const SizedBox(height: 30),

        // Logo kecil
        Container(width: 70, height: 70,
          decoration: BoxDecoration(color: AppColors.gold,
            borderRadius: BorderRadius.circular(18)),
          child: const Center(child: Text('📖', style: TextStyle(fontSize: 36)))),
        const SizedBox(height: 16),

        const Text('Selamat Datang ke LearnSmart!',
          style: TextStyle(color: AppColors.white, fontWeight: FontWeight.w900, fontSize: 22),
          textAlign: TextAlign.center),
        const SizedBox(height: 6),
        const Text('Aplikasi khas untuk membantu kamu belajar\nBahasa Melayu dengan seronok!',
          style: TextStyle(color: AppColors.muted, fontSize: 13, height: 1.5),
          textAlign: TextAlign.center),
        const SizedBox(height: 36),

        // Pilih avatar
        const Align(alignment: Alignment.centerLeft,
          child: Text('PILIH AVATAR',
            style: TextStyle(color: AppColors.muted, fontSize: 11,
              fontWeight: FontWeight.bold, letterSpacing: 0.5))),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10, runSpacing: 10,
          children: _avatars.map((e) {
            final sel = e == _selectedEmoji;
            return GestureDetector(
              onTap: () => setState(() => _selectedEmoji = e),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                width: 54, height: 54,
                decoration: BoxDecoration(
                  color: sel ? AppColors.gold.withOpacity(0.2) : AppColors.navyCard,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: sel ? AppColors.gold : AppColors.divider,
                    width: sel ? 2.5 : 1),
                ),
                child: Center(child: Text(e, style: const TextStyle(fontSize: 26))),
              ),
            );
          }).toList(),
        ),
        const SizedBox(height: 28),

        // Avatar preview besar
        Container(width: 80, height: 80,
          decoration: BoxDecoration(
            color: AppColors.gold.withOpacity(0.15), shape: BoxShape.circle,
            border: Border.all(color: AppColors.gold.withOpacity(0.5), width: 2)),
          child: Center(child: Text(_selectedEmoji,
            style: const TextStyle(fontSize: 40)))),
        const SizedBox(height: 24),

        // Input nama
        const Align(alignment: Alignment.centerLeft,
          child: Text('NAMA PELAJAR',
            style: TextStyle(color: AppColors.muted, fontSize: 11,
              fontWeight: FontWeight.bold, letterSpacing: 0.5))),
        const SizedBox(height: 8),
        TextField(
          controller: _nameCtrl,
          style: const TextStyle(color: AppColors.white, fontSize: 18,
            fontWeight: FontWeight.bold),
          textCapitalization: TextCapitalization.words,
          maxLength: 20,
          decoration: InputDecoration(
            hintText: 'Contoh: Ahmad, Siti, Ali...',
            hintStyle: const TextStyle(color: AppColors.muted, fontSize: 14),
            counterStyle: const TextStyle(color: AppColors.muted),
            filled: true,
            fillColor: AppColors.navyCard,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.divider)),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.divider)),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: const BorderSide(color: AppColors.gold, width: 2)),
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          ),
          onSubmitted: (_) => _proceed(),
        ),
        const SizedBox(height: 28),

        // Butang mula
        SizedBox(width: double.infinity, child: ElevatedButton(
          onPressed: _saving ? null : _proceed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.gold,
            foregroundColor: AppColors.bgDark,
            padding: const EdgeInsets.symmetric(vertical: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 4),
          child: _saving
            ? const SizedBox(width: 22, height: 22,
                child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.bgDark))
            : const Text('MULA BELAJAR! 🚀',
                style: TextStyle(fontWeight: FontWeight.w900, fontSize: 16, letterSpacing: 0.5)),
        )),

        const SizedBox(height: 16),
        const Text('Tiada kata laluan diperlukan.\nData kamu disimpan dalam aplikasi learnsmart ini sahaja.',
          style: TextStyle(color: AppColors.muted, fontSize: 11, height: 1.5),
          textAlign: TextAlign.center),
      ]),
    )),
  );
}
