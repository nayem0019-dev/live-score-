// ─────────────────────────────────────────────────────────
//  models/match_event_model.dart
//  A single event inside a match timeline: goal, card, sub.
// ─────────────────────────────────────────────────────────

enum EventType { goal, yellowCard, redCard, substitution, kickoff, halfTime, fullTime }

extension EventTypeX on EventType {
  String get icon {
    switch (this) {
      case EventType.goal:          return '⚽';
      case EventType.yellowCard:    return '🟨';
      case EventType.redCard:       return '🟥';
      case EventType.substitution:  return '🔄';
      case EventType.kickoff:       return '🏁';
      case EventType.halfTime:      return '⏸';
      case EventType.fullTime:      return '🏆';
    }
  }
}

class MatchEventModel {
  final int _minute;
  final EventType _type;
  final String _playerName;
  final String _teamShortName; // which team this event belongs to
  final String _detail;        // e.g. "Assist: J. Smith"

  int get minute          => _minute;
  EventType get type       => _type;
  String get playerName   => _playerName;
  String get teamShortName=> _teamShortName;
  String get detail       => _detail;

  const MatchEventModel({
    required int minute,
    required EventType type,
    required String playerName,
    required String teamShortName,
    String detail = '',
  })  : _minute = minute,
        _type = type,
        _playerName = playerName,
        _teamShortName = teamShortName,
        _detail = detail;
}
