// ─────────────────────────────────────────────────────────
//  models/team_model.dart
//  Represents a football team.
// ─────────────────────────────────────────────────────────

class TeamModel {
  final String _name;
  final String _shortName;   // e.g. "MUN" for Manchester United
  final String _logoAsset;   // asset path or emoji/initial fallback
  final String _country;

  String get name      => _name;
  String get shortName => _shortName;
  String get logoAsset => _logoAsset;
  String get country   => _country;

  const TeamModel({
    required String name,
    required String shortName,
    required String logoAsset,
    required String country,
  })  : _name = name,
        _shortName = shortName,
        _logoAsset = logoAsset,
        _country = country;
}
