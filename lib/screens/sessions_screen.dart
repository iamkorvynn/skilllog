import 'package:material_ui/material_ui.dart';

import '../core/utils/duration_formatter.dart';
import '../models/practice_session.dart';
import '../models/session_filter.dart';
import '../state/skill_log_controller.dart';
import '../widgets/confirm_dialog.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/session_tile.dart';
import 'log_session_screen.dart';

/// Searchable and filterable practice session log screen.
class SessionsScreen extends StatefulWidget {
  const SessionsScreen({
    super.key,
    required this.controller,
    this.initialSkillId,
  });

  final SkillLogController controller;
  final int? initialSkillId;

  @override
  State<SessionsScreen> createState() => _SessionsScreenState();
}

class _SessionsScreenState extends State<SessionsScreen> {
  late SessionFilter _filter;
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _filter = SessionFilter(skillId: widget.initialSkillId);
    _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _editSession(PracticeSession session) async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => LogSessionScreen(
          controller: widget.controller,
          existingSession: session,
        ),
      ),
    );
  }

  Future<void> _deleteSession(PracticeSession session) async {
    if (session.id == null) return;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Delete session?',
      message: 'This removes the logged minutes and recomputes your streaks.',
      confirmLabel: 'Delete',
      destructive: true,
    );
    if (!confirmed) return;
    await widget.controller.deleteSession(session.id!);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final skills = widget.controller.skills;
        final filtered = widget.controller.filterSessions(_filter);

        return Scaffold(
          appBar: AppBar(title: const Text('Practice Sessions')),
          body: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: TextField(
                  key: const ValueKey('sessions_note_search'),
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Search session notes...',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _filter.query.isNotEmpty
                        ? IconButton(
                            onPressed: () {
                              _searchController.clear();
                              setState(() {
                                _filter = _filter.copyWith(query: '');
                              });
                            },
                            icon: const Icon(Icons.clear_rounded),
                          )
                        : null,
                  ),
                  onChanged: (value) {
                    setState(() {
                      _filter = _filter.copyWith(query: value);
                    });
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: DropdownButtonFormField<int?>(
                  key: const ValueKey('sessions_skill_filter'),
                  initialValue: _filter.skillId,
                  decoration: const InputDecoration(
                    labelText: 'Skill filter',
                  ),
                  items: [
                    const DropdownMenuItem<int?>(
                      value: null,
                      child: Text('All skills'),
                    ),
                    ...skills.map(
                      (s) => DropdownMenuItem<int?>(
                        value: s.id,
                        child: Text(s.name),
                      ),
                    ),
                  ],
                  onChanged: (skillId) {
                    setState(() {
                      _filter = skillId == null
                          ? _filter.copyWith(clearSkillId: true)
                          : _filter.copyWith(skillId: skillId);
                    });
                  },
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  children: DateRangeFilter.values.map((range) {
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        key: ValueKey('date_filter_${range.name}'),
                        label: Text(range.label),
                        selected: _filter.dateRange == range,
                        onSelected: (_) {
                          setState(() {
                            _filter = _filter.copyWith(dateRange: range);
                          });
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              const SizedBox(height: 6),
              if (widget.controller.sessions.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 2, 16, 4),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${filtered.length} session${filtered.length == 1 ? '' : 's'} · ${DurationFormatter.formatMinutes(filtered.fold<int>(0, (sum, s) => sum + s.durationMinutes))}',
                        key: const ValueKey('sessions_summary_text'),
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      if (_filter.isActive)
                        TextButton(
                          key: const ValueKey('sessions_clear_filters_button'),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {
                              _filter = const SessionFilter();
                            });
                          },
                          child: const Text('Clear filters'),
                        ),
                    ],
                  ),
                ),
              Expanded(
                child: filtered.isEmpty
                    ? EmptyStateView(
                        icon: Icons.event_note_rounded,
                        title: widget.controller.sessions.isEmpty
                            ? 'No sessions logged yet'
                            : 'No sessions match filters',
                        subtitle: widget.controller.sessions.isEmpty
                            ? 'Log your first practice session manually or with the timer.'
                            : 'Try changing the note search, skill, or date range.',
                      )
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 10),
                        itemBuilder: (context, index) {
                          final session = filtered[index];
                          final skill =
                              widget.controller.skillById(session.skillId);
                          return SessionTile(
                            session: session,
                            skill: skill,
                            onEdit: () => _editSession(session),
                            onDelete: () => _deleteSession(session),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}
