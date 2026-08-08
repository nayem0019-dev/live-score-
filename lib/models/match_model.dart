// ─────────────────────────────────────────────────────────
//  models/match_model.dart
//
//  OOP Model class for a football match.
//  Demonstrates: constructors, named constructors,
//  encapsulation, fromMap()/toMap() (for mock JSON data),
//  computed getters.
// ─────────────────────────────────────────────────────────

import 'team_model.dart';
import 'match_event_model.dart';

enum MatchStatus { upcoming, live, halfTime, finished }

extension MatchStatusX on MatchStatus {
  String get label {
    switch (this) {
      case MatchStatus.upcoming: return 'Upcoming';
      case MatchStatus.live:     return 'LIVE';
      case MatchStatus.halfTime: return 'HT';
      case MatchStatus.finished: return 'FT';
    }
  }
}

class MatchModel {
  // ── Encapsulation ───────────────────────────────────────
  final String _id;
  final TeamModel _homeTeam;
  final TeamModel _awayTeam;
  final int _homeScore;
  final int _awayScore;
  final MatchStatus _status;
  final int _minute;              // current match minute (for live matches)
  final DateTime _kickoffTime;
  final String _competition;      // e.g. "Premier League"
  final List<MatchEventModel> _events;

  // ── Getters ──────────────────────────────────────────────
  String get id                => _id;
  TeamModel get homeTeam        => _homeTeam;
  TeamModel get awayTeam        => _awayTeam;
  int get homeScore            => _homeScore;
  int get awayScore            => _awayScore;
  MatchStatus get status        => _status;
  int get minute                => _minute;
  DateTime get kickoffTime      => _kickoffTime;
  String get competition        => _competition;
  List<MatchEventModel> get events => List.unmodifiable(_events);

  // Computed getter — is this match currently in progress?
  bool get isLive => _status == MatchStatus.live || _status == MatchStatus.halfTime;

  // Computed getter — friendly score display e.g. "2 - 1"
  String get scoreDisplay => '$_homeScore - $_awayScore';

  // Computed getter — friendly time/status label for the card
  String get statusLabel {
    switch (_status) {
      case MatchStatus.upcoming: return _formattedKickoff;
      case MatchStatus.live:     return "$_minute'";
      case MatchStatus.halfTime: return 'HT';
      case MatchStatus.finished: return 'FT';
    }
  }

  String get _formattedKickoff {
    final h = _kickoffTime.hour.toString().padLeft(2, '0');
    final m = _kickoffTime.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }

  // ── Main constructor ─────────────────────────────────────
  const MatchModel({
    required String id,
    required TeamModel homeTeam,
    required TeamModel awayTeam,
    int homeScore = 0,
    int awayScore = 0,
    required MatchStatus status,
    int minute = 0,
    required DateTime kickoffTime,
    required String competition,
    List<MatchEventModel> events = const [],
  })  : _id = id,
        _homeTeam = homeTeam,
        _awayTeam = awayTeam,
        _homeScore = homeScore,
        _awayScore = awayScore,
        _status = status,
        _minute = minute,
        _kickoffTime = kickoffTime,
        _competition = competition,
        _events = events;

  // ── Named constructor ─────────────────────────────────────
  // Quickly build an "upcoming" fixture with 0-0 and no minute yet.
  MatchModel.upcomingFixture({
    required String id,
    required TeamModel homeTeam,
    required TeamModel awayTeam,
    required DateTime kickoffTime,
    required String competition,
  }) : this(
          id: id,
          homeTeam: homeTeam,
          awayTeam: awayTeam,
          status: MatchStatus.upcoming,
          kickoffTime: kickoffTime,
          competition: competition,
        );

  // ── copyWith — returns a NEW MatchModel (used to simulate live ticks) ──
  MatchModel copyWith({
    int? homeScore,
    int? awayScore,
    MatchStatus? status,
    int? minute,
    List<MatchEventModel>? events,
  }) {
    return MatchModel(
      id: _id,
      homeTeam: _homeTeam,
      awayTeam: _awayTeam,
      homeScore: homeScore ?? _homeScore,
      awayScore: awayScore ?? _awayScore,
      status: status ?? _status,
      minute: minute ?? _minute,
      kickoffTime: _kickoffTime,
      competition: _competition,
      events: events ?? _events,
    );
  }
}
