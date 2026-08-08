// ─────────────────────────────────────────────────────────
//  widgets/team_badge.dart
//  Reusable circular badge showing a team's colour dot/emoji.
//  Since we have no real logo images (mock data, no network),
//  we render a colored circle with the team's emoji + initials.
// ─────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import '../models/team_model.dart';

class TeamBadge extends StatelessWidget {
  final TeamModel team;
  final double size;

  const TeamBadge({super.key, required this.team, this.size = 40});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: const Color(0xFFF0F0F5),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFE0E0E0)),
      ),
      child: Text(team.logoAsset, style: TextStyle(fontSize: size * 0.5)),
    );
  }
}
