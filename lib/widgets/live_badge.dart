// ─────────────────────────────────────────────────────────
//  widgets/live_badge.dart
//  Small pulsing-style "LIVE" pill shown on live match cards.
// ─────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class LiveBadge extends StatelessWidget {
  final String label;
  const LiveBadge({super.key, required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.live,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: [
        Container(width: 6, height: 6,
            decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle)),
        const SizedBox(width: 4),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 10,
            fontWeight: FontWeight.w800, letterSpacing: 0.3)),
      ]),
    );
  }
}
