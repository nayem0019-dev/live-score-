// ─────────────────────────────────────────────────────────
//  services/mock_score_service.dart
//
//  Simulates a live sports API entirely offline.
//  Holds a list of matches in memory and periodically
//  "ticks" the live ones forward — incrementing the minute
//  and occasionally adding a goal/card event — so the UI
//  updates exactly like it would with a real live-score API.
//
//  Screens never build match data themselves — they always
//  go through this service, the same way they would call a
//  real API service.
// ─────────────────────────────────────────────────────────

import 'dart:async';
import 'dart:math';
import '../models/match_model.dart';
import '../models/team_model.dart';
import '../models/match_event_model.dart';

class MockScoreService {
  MockScoreService._internal() {
    _matches = _buildInitialMatches();
    _startLiveTicker();
  }

  // Singleton — the whole app shares ONE instance so all
  // screens see the same live-updating match list.
  static final MockScoreService instance = MockScoreService._internal();

  late List<MatchModel> _matches;
  final _random = Random();
  Timer? _ticker;

  final StreamController<List<MatchModel>> _controller =
      StreamController<List<MatchModel>>.broadcast();

  // ── Public stream — screens subscribe to this ────────────
  Stream<List<MatchModel>> get matchesStream => _controller.stream;
  List<MatchModel> get currentMatches => List.unmodifiable(_matches);

  MatchModel? matchById(String id) {
    try {
      return _matches.firstWhere((m) => m.id == id);
    } catch (_) {
      return null;
    }
  }

  // ── The "live" simulation loop ───────────────────────────
  void _startLiveTicker() {
    _ticker = Timer.periodic(const Duration(seconds: 4), (_) {
      _matches = _matches.map((m) {
        if (m.status != MatchStatus.live) return m;

        var newMinute = m.minute + 1;
        var newEvents = m.events;
        var newHome = m.homeScore;
        var newAway = m.awayScore;
        var newStatus = m.status;

        // Random chance of a goal each tick (~12%)
        if (_random.nextDouble() < 0.12) {
          final isHomeGoal = _random.nextBool();
          if (isHomeGoal) newHome++; else newAway++;
          newEvents = [
            ...newEvents,
            MatchEventModel(
              minute: newMinute,
              type: EventType.goal,
              playerName: _randomPlayerName(),
              teamShortName: isHomeGoal ? m.homeTeam.shortName : m.awayTeam.shortName,
            ),
          ];
        }
        // Random chance of a yellow card (~8%)
        else if (_random.nextDouble() < 0.08) {
          final isHomeCard = _random.nextBool();
          newEvents = [
            ...newEvents,
            MatchEventModel(
              minute: newMinute,
              type: EventType.yellowCard,
              playerName: _randomPlayerName(),
              teamShortName: isHomeCard ? m.homeTeam.shortName : m.awayTeam.shortName,
            ),
          ];
        }

        // Half-time at minute 45
        if (newMinute == 45 && m.status == MatchStatus.live) {
          newStatus = MatchStatus.halfTime;
        }
        // Full-time at minute 90
        if (newMinute >= 90) {
          newStatus = MatchStatus.finished;
          newEvents = [
            ...newEvents,
            MatchEventModel(minute: 90, type: EventType.fullTime,
                playerName: '', teamShortName: ''),
          ];
        }

        return m.copyWith(
          minute: newMinute,
          homeScore: newHome,
          awayScore: newAway,
          status: newStatus,
          events: newEvents,
        );
      }).toList();

      _controller.add(_matches);
    });
  }

  // Resume a half-time match back to live (simulates 2nd half kickoff)
  void resumeFromHalfTime(String matchId) {
    _matches = _matches.map((m) {
      if (m.id == matchId && m.status == MatchStatus.halfTime) {
        return m.copyWith(status: MatchStatus.live);
      }
      return m;
    }).toList();
    _controller.add(_matches);
  }

  void dispose() {
    _ticker?.cancel();
    _controller.close();
  }

  String _randomPlayerName() {
    const names = ['J. Silva', 'M. Torres', 'K. Adebayo', 'R. Costa',
        'D. Novak', 'L. Fernandez', 'A. Haaland', 'T. Müller',
        'P. Saka', 'B. Fernandes'];
    return names[_random.nextInt(names.length)];
  }

  // ── Mock teams ─────────────────────────────────────────────
  static const _redFalcons  = TeamModel(name: 'Red Falcons FC', shortName: 'RFC', logoAsset: '🔴', country: 'England');
  static const _blueLions   = TeamModel(name: 'Blue Lions United', shortName: 'BLU', logoAsset: '🔵', country: 'Spain');
  static const _goldenEagles= TeamModel(name: 'Golden Eagles', shortName: 'GLE', logoAsset: '🟡', country: 'Germany');
  static const _greenWolves = TeamModel(name: 'Green Wolves', shortName: 'GRW', logoAsset: '🟢', country: 'Italy');
  static const _silverSharks= TeamModel(name: 'Silver Sharks', shortName: 'SLS', logoAsset: '⚪', country: 'France');
  static const _blackPanthers=TeamModel(name: 'Black Panthers', shortName: 'BLP', logoAsset: '⚫', country: 'Portugal');
  static const _purpleTigers= TeamModel(name: 'Purple Tigers', shortName: 'PPT', logoAsset: '🟣', country: 'Brazil');
  static const _orangeBears = TeamModel(name: 'Orange Bears', shortName: 'ORB', logoAsset: '🟠', country: 'Argentina');

  // ── Seed data for the app ───────────────────────────────────
  List<MatchModel> _buildInitialMatches() {
    final now = DateTime.now();
    return [
      // Two LIVE matches
      MatchModel(
        id: 'm1',
        homeTeam: _redFalcons,
        awayTeam: _blueLions,
        homeScore: 1,
        awayScore: 0,
        status: MatchStatus.live,
        minute: 23,
        kickoffTime: now.subtract(const Duration(minutes: 23)),
        competition: 'Premier League',
        events: [
          const MatchEventModel(minute: 0, type: EventType.kickoff, playerName: '', teamShortName: ''),
          const MatchEventModel(minute: 15, type: EventType.goal, playerName: 'A. Haaland', teamShortName: 'RFC'),
        ],
      ),
      MatchModel(
        id: 'm2',
        homeTeam: _goldenEagles,
        awayTeam: _greenWolves,
        homeScore: 2,
        awayScore: 2,
        status: MatchStatus.live,
        minute: 67,
        kickoffTime: now.subtract(const Duration(minutes: 67)),
        competition: 'Champions League',
        events: [
          const MatchEventModel(minute: 0, type: EventType.kickoff, playerName: '', teamShortName: ''),
          const MatchEventModel(minute: 12, type: EventType.goal, playerName: 'T. Müller', teamShortName: 'GLE'),
          const MatchEventModel(minute: 34, type: EventType.goal, playerName: 'P. Saka', teamShortName: 'GRW'),
          const MatchEventModel(minute: 51, type: EventType.yellowCard, playerName: 'D. Novak', teamShortName: 'GLE'),
          const MatchEventModel(minute: 58, type: EventType.goal, playerName: 'B. Fernandes', teamShortName: 'GLE'),
          const MatchEventModel(minute: 63, type: EventType.goal, playerName: 'L. Fernandez', teamShortName: 'GRW'),
        ],
      ),

      // Upcoming matches
      MatchModel.upcomingFixture(
        id: 'm3', homeTeam: _silverSharks, awayTeam: _blackPanthers,
        kickoffTime: now.add(const Duration(hours: 2)),
        competition: 'La Liga',
      ),
      MatchModel.upcomingFixture(
        id: 'm4', homeTeam: _purpleTigers, awayTeam: _orangeBears,
        kickoffTime: now.add(const Duration(hours: 4)),
        competition: 'Serie A',
      ),
      MatchModel.upcomingFixture(
        id: 'm5', homeTeam: _blueLions, awayTeam: _goldenEagles,
        kickoffTime: now.add(const Duration(days: 1)),
        competition: 'Premier League',
      ),

      // Finished matches
      MatchModel(
        id: 'm6',
        homeTeam: _greenWolves,
        awayTeam: _redFalcons,
        homeScore: 1,
        awayScore: 3,
        status: MatchStatus.finished,
        minute: 90,
        kickoffTime: now.subtract(const Duration(hours: 5)),
        competition: 'Serie A',
        events: [
          const MatchEventModel(minute: 8, type: EventType.goal, playerName: 'A. Haaland', teamShortName: 'RFC'),
          const MatchEventModel(minute: 29, type: EventType.goal, playerName: 'K. Adebayo', teamShortName: 'GRW'),
          const MatchEventModel(minute: 55, type: EventType.goal, playerName: 'M. Torres', teamShortName: 'RFC'),
          const MatchEventModel(minute: 81, type: EventType.goal, playerName: 'R. Costa', teamShortName: 'RFC'),
          const MatchEventModel(minute: 90, type: EventType.fullTime, playerName: '', teamShortName: ''),
        ],
      ),
      MatchModel(
        id: 'm7',
        homeTeam: _blackPanthers,
        awayTeam: _purpleTigers,
        homeScore: 0,
        awayScore: 0,
        status: MatchStatus.finished,
        minute: 90,
        kickoffTime: now.subtract(const Duration(hours: 8)),
        competition: 'Champions League',
        events: [
          const MatchEventModel(minute: 90, type: EventType.fullTime, playerName: '', teamShortName: ''),
        ],
      ),
    ];
  }
}
