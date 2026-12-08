import 'package:material_ui/material_ui.dart';

import '../models/skill.dart';
import '../state/skill_log_controller.dart';
import '../state/timer_controller.dart';
import '../widgets/empty_state_view.dart';
import '../widgets/skill_card.dart';
import 'add_edit_skill_screen.dart';
import 'log_session_screen.dart';
import 'skill_detail_screen.dart';
import 'timer_screen.dart';

/// Sort order options for [SkillsListScreen].
enum SkillSortOrder {
  focusAndName('Focus & Name'),
  mostPractised('Most Practised'),
  currentStreak('Current Streak');

  const SkillSortOrder(this.label);
  final String label;
}

/// Skills directory with name search, category filter, focus highlight, and add FAB.
class SkillsListScreen extends StatefulWidget {
  const SkillsListScreen({
    super.key,
    required this.controller,
    required this.timerController,
  });

  final SkillLogController controller;
  final TimerController timerController;

  @override
  State<SkillsListScreen> createState() => _SkillsListScreenState();
}

class _SkillsListScreenState extends State<SkillsListScreen> {
  String _searchQuery = '';
  String? _selectedCategory;
  SkillSortOrder _sortOrder = SkillSortOrder.focusAndName;

  Future<void> _openAddSkill() async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => AddEditSkillScreen(controller: widget.controller),
      ),
    );
  }

  Future<void> _openDetail(Skill skill) async {
    if (skill.id == null) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => SkillDetailScreen(
          controller: widget.controller,
          timerController: widget.timerController,
          skillId: skill.id!,
        ),
      ),
    );
  }

  Future<void> _quickLog(Skill skill) async {
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => LogSessionScreen(
          controller: widget.controller,
          initialSkillId: skill.id,
        ),
      ),
    );
  }

  Future<void> _quickTimer(Skill skill) async {
    if (widget.timerController.isIdle && !widget.timerController.hasElapsedTime) {
      widget.timerController.selectSkill(skill.id);
    }
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => TimerScreen(
          controller: widget.controller,
          timerController: widget.timerController,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (context, _) {
        final allSkills = widget.controller.skills;
        final categories = allSkills.map((s) => s.category).toSet().toList()
          ..sort();

        final q = _searchQuery.trim().toLowerCase();
        final filtered = allSkills.where((s) {
          if (_selectedCategory != null && s.category != _selectedCategory) {
            return false;
          }
          if (q.isNotEmpty && !s.name.toLowerCase().contains(q)) {
            return false;
          }
          return true;
        }).toList();

        if (_sortOrder != SkillSortOrder.focusAndName) {
          filtered.sort((a, b) {
            final sa = widget.controller.statsForSkill(a);
            final sb = widget.controller.statsForSkill(b);
            if (_sortOrder == SkillSortOrder.mostPractised) {
              final cmp = sb.totalMinutes.compareTo(sa.totalMinutes);
              if (cmp != 0) return cmp;
            } else {
              final cmp = sb.currentStreak.compareTo(sa.currentStreak);
              if (cmp != 0) return cmp;
            }
            return a.name.toLowerCase().compareTo(b.name.toLowerCase());
          });
        }

        return Scaffold(
          appBar: AppBar(
            title: const Text('Skills'),
            actions: [
              if (allSkills.length > 1)
                PopupMenuButton<SkillSortOrder>(
                  key: const ValueKey('skills_sort_menu'),
                  tooltip: 'Sort skills',
                  initialValue: _sortOrder,
                  icon: const Icon(Icons.sort_rounded),
                  onSelected: (order) => setState(() => _sortOrder = order),
                  itemBuilder: (_) => SkillSortOrder.values
                      .map(
                        (order) => CheckedPopupMenuItem<SkillSortOrder>(
                          value: order,
                          checked: _sortOrder == order,
                          child: Text(order.label),
                        ),
                      )
                      .toList(),
                ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            key: const ValueKey('add_skill_fab'),
            onPressed: _openAddSkill,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add Skill'),
          ),
          body: allSkills.isEmpty
              ? EmptyStateView(
                  icon: Icons.layers_rounded,
                  title: 'No skills tracked yet',
                  subtitle:
                      'Add guitar, coding, Spanish, fitness, or any skill you want to build.',
                  actionLabel: 'Add First Skill',
                  onAction: _openAddSkill,
                )
              : Column(
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                      child: TextField(
                        key: const ValueKey('skills_search_field'),
                        decoration: InputDecoration(
                          hintText: 'Search skills by name...',
                          prefixIcon: const Icon(Icons.search_rounded),
                          suffixIcon: _searchQuery.isNotEmpty
                              ? IconButton(
                                  onPressed: () =>
                                      setState(() => _searchQuery = ''),
                                  icon: const Icon(Icons.clear_rounded),
                                )
                              : null,
                        ),
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                      ),
                    ),
                    if (categories.length > 1)
                      SizedBox(
                        height: 44,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          children: [
                            Padding(
                              padding: const EdgeInsets.only(right: 8),
                              child: ChoiceChip(
                                label: const Text('All'),
                                selected: _selectedCategory == null,
                                onSelected: (_) =>
                                    setState(() => _selectedCategory = null),
                              ),
                            ),
                            ...categories.map(
                              (cat) => Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(cat),
                                  selected: _selectedCategory == cat,
                                  onSelected: (_) =>
                                      setState(() => _selectedCategory = cat),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    Expanded(
                      child: filtered.isEmpty
                          ? const EmptyStateView(
                              icon: Icons.search_off_rounded,
                              title: 'No matching skills',
                              subtitle:
                                  'Try a different skill name or category filter.',
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                8,
                                16,
                                96,
                              ),
                              itemCount: filtered.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final skill = filtered[index];
                                final stats =
                                    widget.controller.statsForSkill(skill);
                                return SkillCard(
                                  skill: skill,
                                  stats: stats,
                                  onTap: () => _openDetail(skill),
                                  onQuickLog: () => _quickLog(skill),
                                  onQuickTimer: () => _quickTimer(skill),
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
