import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

// ── XP bar ─────────────────────────────────────────────────────────────────────
class XpBar extends StatelessWidget {
  final double value;
  final Color color;
  final double height;
  const XpBar({super.key, required this.value, this.color = AppColors.gold, this.height = 6});

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(10),
    child: LinearProgressIndicator(
      value: value.clamp(0.0, 1.0), minHeight: height,
      backgroundColor: AppColors.divider,
      valueColor: AlwaysStoppedAnimation(color),
    ),
  );
}

// ── Status bar (level + XP pill) ───────────────────────────────────────────────
class StatusBar extends StatelessWidget {
  final int appLevel, xp;
  final bool showIcons;
  const StatusBar({super.key, required this.appLevel, required this.xp, this.showIcons = true});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.max,
    children: [
      _Pill(label: 'LV $appLevel', color: AppColors.gold),
      const SizedBox(width: 8),
      const Text('⭐', style: TextStyle(fontSize: 14)),
      const SizedBox(width: 4),
      Text('$xp XP', style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 14)),
      const Spacer(),
      if (showIcons) ...[
        const Icon(Icons.refresh, color: AppColors.muted, size: 20),
        const SizedBox(width: 12),
        const Icon(Icons.volume_up, color: AppColors.muted, size: 20),
      ],
    ],
  );
}

class _Pill extends StatelessWidget {
  final String label;
  final Color color;
  const _Pill({required this.label, required this.color});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)),
    child: Text(label, style: const TextStyle(color: AppColors.bgDark, fontWeight: FontWeight.w900, fontSize: 12)),
  );
}

// ── Quiz top bar ────────────────────────────────────────────────────────────────
class QuizTopBar extends StatelessWidget {
  final String title;
  final int current, total;
  final int xp, appLevel;
  final Color color;
  final VoidCallback onBack;

  const QuizTopBar({super.key,
    required this.title, required this.current, required this.total,
    required this.xp, required this.appLevel,
    required this.onBack, required this.color,
  });

  @override
  Widget build(BuildContext context) => Container(
    color: AppColors.bgDark,
    padding: EdgeInsets.only(top: MediaQuery.of(context).padding.top + 8, left: 16, right: 16, bottom: 10),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          _Pill(label: 'LV $appLevel', color: AppColors.gold),
          const SizedBox(width: 8),
          const Text('⭐', style: TextStyle(fontSize: 14)),
          const SizedBox(width: 4),
          Text('$xp XP', style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 14)),
          const Spacer(),
          const Icon(Icons.refresh, color: AppColors.muted, size: 20),
          const SizedBox(width: 12),
          const Icon(Icons.volume_up, color: AppColors.muted, size: 20),
        ]),
        const SizedBox(height: 10),
        Row(children: [
          GestureDetector(onTap: onBack,
            child: const Icon(Icons.arrow_back, color: AppColors.white, size: 22)),
          const SizedBox(width: 10),
          Expanded(
            child: Text(title, style: const TextStyle(color: AppColors.white, fontWeight: FontWeight.bold, fontSize: 17)),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AppColors.gold.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.gold.withOpacity(0.4)),
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Text('⭐', style: TextStyle(fontSize: 12)),
              const SizedBox(width: 4),
              Text('+0 XP', style: const TextStyle(color: AppColors.gold, fontWeight: FontWeight.bold, fontSize: 12)),
            ]),
          ),
        ]),
        const SizedBox(height: 10),
        Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
          Text('SOALAN $current DARIPADA $total',
            style: const TextStyle(color: AppColors.muted, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 0.5)),
          Text('${((current / total) * 100).toInt()}%',
            style: TextStyle(color: color, fontSize: 11, fontWeight: FontWeight.bold)),
        ]),
        const SizedBox(height: 4),
        XpBar(value: current / total, color: color, height: 6),
      ],
    ),
  );
}

// ── Answer choice button ────────────────────────────────────────────────────────
enum AnswerState { idle, correct, wrong }

class ChoiceButton extends StatelessWidget {
  final String label;
  final AnswerState state;
  final VoidCallback? onTap;

  const ChoiceButton({super.key, required this.label, required this.state, this.onTap});

  @override
  Widget build(BuildContext context) {
    Color bg, border;
    switch (state) {
      case AnswerState.correct: bg = AppColors.greenLight; border = AppColors.green; break;
      case AnswerState.wrong:   bg = AppColors.redLight;   border = AppColors.red;   break;
      default: bg = AppColors.white; border = AppColors.border;
    }
    return GestureDetector(
      onTap: state == AnswerState.idle ? onTap : null,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        decoration: BoxDecoration(
          color: bg, border: Border.all(color: border, width: 1.5),
          borderRadius: BorderRadius.circular(10),
        ),
        padding: const EdgeInsets.symmetric(vertical: 13),
        child: Center(child: Text(label,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14,
            color: AppColors.textDark))),
      ),
    );
  }
}