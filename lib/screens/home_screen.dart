// ─────────────────────────────────────────────────────────
//  screens/home_screen.dart
//
//  Main screen with 3 tabs: Live / Upcoming / Finished.
//  Subscribes to MockScoreService's stream so scores update
//  automatically every few seconds without any user action —
//  exactly like a real live-score app.
// ─────────────────────────────────────────────────────────
import 'package:flutter/material.dart';
import '../models/match_model.dart';
import '../services/mock_score_service.dart';
import '../utils/app_colors.dart';
import '../widgets/match_card.dart';
import '../widgets/empty_state.dart';
import 'match_details_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  List<MatchModel> _filterBySearch(List<MatchModel> matches) {
    if (_searchQuery.isEmpty) return matches;
    final q = _searchQuery.toLowerCase();
    return matches.where((m) =>
        m.homeTeam.name.toLowerCase().contains(q) ||
        m.awayTeam.name.toLowerCase().contains(q) ||
        m.competition.toLowerCase().contains(q)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Live Scores'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          indicatorWeight: 3,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white70,
          tabs: const [
            Tab(text: 'Live'),
            Tab(text: 'Upcoming'),
            Tab(text: 'Finished'),
          ],
        ),
      ),
      body: Column(children: [
        // ── Search bar ─────────────────────────────────
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
          child: TextField(
            onChanged: (v) => setState(() => _searchQuery = v),
            decoration: InputDecoration(
              hintText: 'Search team or competition...',
              prefixIcon: const Icon(Icons.search, size: 20),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 0, horizontal: 14),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none),
            ),
          ),
        ),

        // ── Live stream of matches ────────────────────
        Expanded(
          child: StreamBuilder<List<MatchModel>>(
            stream: MockScoreService.instance.matchesStream,
            initialData: MockScoreService.instance.currentMatches,
            builder: (context, snapshot) {
              final all = snapshot.data ?? [];
              final live = _filterBySearch(
                  all.where((m) => m.isLive).toList());
              final upcoming = _filterBySearch(
                  all.where((m) => m.status == MatchStatus.upcoming).toList());
              final finished = _filterBySearch(
                  all.where((m) => m.status == MatchStatus.finished).toList());

              return TabBarView(controller: _tabController, children: [
                _MatchListView(matches: live, emptyIcon: Icons.sports_soccer,
                    emptyTitle: 'No live matches',
                    emptySubtitle: 'Check back later for live action'),
                _MatchListView(matches: upcoming, emptyIcon: Icons.schedule,
                    emptyTitle: 'No upcoming matches',
                    emptySubtitle: 'New fixtures will appear here'),
                _MatchListView(matches: finished, emptyIcon: Icons.check_circle_outline,
                    emptyTitle: 'No finished matches',
                    emptySubtitle: 'Completed matches will appear here'),
              ]);
            },
          ),
        ),
      ]),
    );
  }
}

class _MatchListView extends StatelessWidget {
  final List<MatchModel> matches;
  final IconData emptyIcon;
  final String emptyTitle;
  final String emptySubtitle;

  const _MatchListView({required this.matches, required this.emptyIcon,
      required this.emptyTitle, required this.emptySubtitle});

  @override
  Widget build(BuildContext context) {
    if (matches.isEmpty) {
      return EmptyState(icon: emptyIcon, title: emptyTitle, subtitle: emptySubtitle);
    }
    // Pull-to-refresh — since data is mock/in-memory, this just
    // re-triggers a rebuild, but mirrors real API-refresh UX.
    return RefreshIndicator(
      color: AppColors.primary,
      onRefresh: () async => Future.delayed(const Duration(milliseconds: 500)),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        itemCount: matches.length,
        itemBuilder: (_, i) => MatchCard(
          match: matches[i],
          onTap: () => Navigator.push(context, MaterialPageRoute(
              builder: (_) => MatchDetailsScreen(matchId: matches[i].id))),
        ),
      ),
    );
  }
}
