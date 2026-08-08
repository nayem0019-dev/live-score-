// ─────────────────────────────────────────────────────────
//  widgets/event_tile.dart
//  One row in the match timeline (goal, card, kickoff, etc).
// ─────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import '../models/match_event_model.dart';
import '../utils/app_colors.dart';

class EventTile extends StatelessWidget {
  final MatchEventModel event;
  final bool isHomeTeamEvent; // controls left/right alignment

  const EventTile({super.key, required this.event, required this.isHomeTeamEvent});

  @override
  Widget build(BuildContext context) {
    // Kickoff / half-time / full-time are centered system events
    final isSystemEvent = event.type == EventType.kickoff ||
        event.type == EventType.halfTime || event.type == EventType.fullTime;

    if (isSystemEvent) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
              color: const Color(0xFFF0F0F5),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text('${event.type.icon}  ${_systemLabel(event.type)}',
                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600,
                    color: AppColors.textGrey)),
          ),
        ),
      );
    }

    final content = Row(
      mainAxisAlignment:
          isHomeTeamEvent ? MainAxisAlignment.start : MainAxisAlignment.end,
      children: [
        if (isHomeTeamEvent) ...[
          Text(event.type.icon, style: const TextStyle(fontSize: 16)),
          const SizedBox(width: 8),
          Text(event.playerName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
        ] else ...[
          Text(event.playerName, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
          const SizedBox(width: 8),
          Text(event.type.icon, style: const TextStyle(fontSize: 16)),
        ],
      ],
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(children: [
        Expanded(child: isHomeTeamEvent ? content : const SizedBox()),
        Container(
          width: 36,
          alignment: Alignment.center,
          child: Text("${event.minute}'",
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700,
                  color: AppColors.textGrey)),
        ),
        Expanded(child: !isHomeTeamEvent ? content : const SizedBox()),
      ]),
    );
  }

  String _systemLabel(EventType type) {
    switch (type) {
      case EventType.kickoff:  return 'Kick-off';
      case EventType.halfTime: return 'Half-time';
      case EventType.fullTime: return 'Full-time';
      default: return '';
    }
  }
}
