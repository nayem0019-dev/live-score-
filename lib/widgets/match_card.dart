// ─────────────────────────────────────────────────────────
//  widgets/match_card.dart
//  Reusable card showing one match: teams, score, status.
//  Used in the Live / Upcoming / Finished tabs.
// ─────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import '../models/match_model.dart';
import '../utils/app_colors.dart';
import 'team_badge.dart';
import 'live_badge.dart';

class MatchCard extends StatelessWidget {
  final MatchModel match;
  final VoidCallback onTap;

  const MatchCard({super.key, required this.match, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(children: [
            // ── Top row: competition + status ────────────
            Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text(match.competition,
                  style: const TextStyle(fontSize: 11, color: AppColors.textGrey,
                      fontWeight: FontWeight.w600)),
              match.isLive
                  ? LiveBadge(label: match.status == MatchStatus.halfTime
                      ? 'HT' : "${match.minute}'")
                  : Text(match.statusLabel,
                      style: TextStyle(fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: match.status == MatchStatus.finished
                              ? AppColors.textGrey : AppColors.primary)),
            ]),
            const SizedBox(height: 12),

            // ── Middle row: home team | score | away team ──
            Row(children: [
              Expanded(
                child: Row(children: [
                  TeamBadge(team: match.homeTeam, size: 34),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(match.homeTeam.name,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis),
                  ),
                ]),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                margin: const EdgeInsets.symmetric(horizontal: 8),
                decoration: BoxDecoration(
                  color: match.isLive
                      ? AppColors.primary.withOpacity(0.08) : const Color(0xFFF0F0F5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  match.status == MatchStatus.upcoming ? 'VS' : match.scoreDisplay,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800,
                      color: match.isLive ? AppColors.primary : AppColors.textDark),
                ),
              ),
              Expanded(
                child: Row(children: [
                  Expanded(
                    child: Text(match.awayTeam.name,
                        textAlign: TextAlign.right,
                        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                        overflow: TextOverflow.ellipsis),
                  ),
                  const SizedBox(width: 10),
                  TeamBadge(team: match.awayTeam, size: 34),
                ]),
              ),
            ]),
          ]),
        ),
      ),
    );
  }
}
