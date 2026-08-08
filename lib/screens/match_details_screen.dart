// ─────────────────────────────────────────────────────────
//  screens/match_details_screen.dart
//
//  Shows one match in detail: big scoreboard + full timeline
//  of events. Subscribes to the same live stream, filtered
//  down to this one match, so the score/minute/events update
//  in real time while the user is viewing this screen.
// ─────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import '../models/match_model.dart';
import '../services/mock_score_service.dart';
import '../utils/app_colors.dart';
import '../widgets/team_badge.dart';
import '../widgets/live_badge.dart';
import '../widgets/event_tile.dart';
import '../widgets/empty_state.dart';

class MatchDetailsScreen extends StatelessWidget {
  final String matchId;
  const MatchDetailsScreen({super.key, required this.matchId});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Match Details')),
      body: StreamBuilder<List<MatchModel>>(
        stream: MockScoreService.instance.matchesStream,
        initialData: MockScoreService.instance.currentMatches,
        builder: (context, snapshot) {
          final match = (snapshot.data ?? [])
              .where((m) => m.id == matchId)
              .cast<MatchModel?>()
              .firstWhere((m) => m != null, orElse: () => null);

          if (match == null) {
            return const EmptyState(icon: Icons.error_outline,
                title: 'Match not found', subtitle: '');
          }

          return SingleChildScrollView(
            child: Column(children: [
              _Scoreboard(match: match),
              const SizedBox(height: 12),
              _Timeline(match: match),
              const SizedBox(height: 24),
            ]),
          );
        },
      ),
    );
  }
}

// ── Big scoreboard header ─────────────────────────────────
class _Scoreboard extends StatelessWidget {
  final MatchModel match;
  const _Scoreboard({required this.match});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColors.primary,
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
      child: Column(children: [
        Text(match.competition,
            style: const TextStyle(color: Colors.white70, fontSize: 12,
                fontWeight: FontWeight.w600)),
        const SizedBox(height: 6),
        match.isLive
            ? LiveBadge(label: match.status == MatchStatus.halfTime
                ? 'HALF-TIME' : "${match.minute}' LIVE")
            : Text(match.statusLabel,
                style: const TextStyle(color: Colors.white, fontSize: 12,
                    fontWeight: FontWeight.w700)),
        const SizedBox(height: 20),
        Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [
          _TeamColumn(team: match.homeTeam),
          Column(children: [
            Text(match.scoreDisplay,
                style: const TextStyle(color: Colors.white, fontSize: 40,
                    fontWeight: FontWeight.w900)),
            if (match.status == MatchStatus.upcoming)
              Text('Kickoff', style: TextStyle(color: Colors.white.withOpacity(0.7), fontSize: 11)),
          ]),
          _TeamColumn(team: match.awayTeam),
        ]),
      ]),
    );
  }
}

class _TeamColumn extends StatelessWidget {
  final dynamic team;
  const _TeamColumn({required this.team});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        width: 56, height: 56,
        decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: Text(team.logoAsset, style: const TextStyle(fontSize: 28)),
      ),
      const SizedBox(height: 8),
      SizedBox(
        width: 100,
        child: Text(team.name, textAlign: TextAlign.center,
            style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.w700),
            maxLines: 2, overflow: TextOverflow.ellipsis),
      ),
    ]);
  }
}

// ── Event timeline ──────────────────────────────────────────
class _Timeline extends StatelessWidget {
  final MatchModel match;
  const _Timeline({required this.match});

  @override
  Widget build(BuildContext context) {
    final events = match.events.toList()
      ..sort((a, b) => a.minute.compareTo(b.minute));

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('Match Timeline',
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        if (events.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(child: Text('No events yet',
                style: TextStyle(color: AppColors.textGrey, fontSize: 13))),
          )
        else
          ...events.map((e) => EventTile(
                event: e,
                isHomeTeamEvent: e.teamShortName == match.homeTeam.shortName,
              )),
      ]),
    );
  }
}
