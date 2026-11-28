import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:client/app/theme/app_colors.dart';
import 'package:client/app/theme/app_text_styles.dart';
import 'package:client/core/widgets/app_stat_card.dart';
import 'package:client/core/widgets/app_empty_state.dart';
import 'package:client/core/widgets/animated_entrance.dart';
import 'package:client/features/auth/providers/auth_provider.dart';
import 'package:client/features/home/providers/home_provider.dart';
import 'package:client/features/todos/models/todo_model.dart';
import 'package:client/features/todos/providers/todo_provider.dart';
import 'package:client/features/todos/widgets/todo_item.dart';
import 'package:provider/provider.dart';

/// Home dashboard screen.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // Loading changes provider state immediately. Defer it until after the
    // first frame so the provider does not notify dependents while the router
    // and inherited widgets are still building this screen.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _loadData();
    });
  }

  Future<void> _loadData() async {
    final homeProvider = context.read<HomeProvider>();
    final todoProvider = context.read<TodoProvider>();
    await todoProvider.loadTodos();
    if (!mounted) return;
    await homeProvider.loadDashboard(todoProvider.todos);
  }

  String _greeting({DateTime? now}) {
    final hour = (now ?? DateTime.now()).hour;

    if (hour >= 5 && hour < 12) return 'Good morning'; // 5:00 to 11:59
    if (hour >= 12 && hour < 17) return 'Good afternoon'; // 12:00 to 16:59
    if (hour >= 17 && hour < 21) return 'Good evening'; // 17:00 to 20:59
    return 'Good night'; // 21:00 to 04:59
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final home = context.watch<HomeProvider>();
    final todos = context.watch<TodoProvider>();

    final userName = auth.user?.fullName.split(' ').first ?? 'there';
    final stats = home.stats;
    final activeTodos = todos.todos
        .where(
          (todo) =>
              todo.status == TodoStatus.pending ||
              todo.status == TodoStatus.inProgress,
        )
        .take(3)
        .toList();
    final upcomingTodos = todos.todos
        .where(
          (t) =>
              !t.isCompleted &&
              t.dueDate != null &&
              !t.isOverdue &&
              !t.isDueToday,
        )
        .take(3)
        .toList();

    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: SafeArea(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 300),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            transitionBuilder: (child, animation) =>
                FadeTransition(opacity: animation, child: child),
            child: home.isLoading || todos.isLoading
                ? const Center(
                    key: ValueKey('dashboard-loading'),
                    child: CircularProgressIndicator(),
                  )
                : SingleChildScrollView(
                    key: const ValueKey('dashboard-content'),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedEntrance(
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${_greeting()},',
                                      style: AppTextStyles.bodyMedium(context)
                                          .copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                    Text(
                                      userName,
                                      style: AppTextStyles.headlineLarge(
                                        context,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Let’s make today count.',
                                      style: AppTextStyles.bodySmall(context)
                                          .copyWith(
                                            color: Theme.of(context)
                                                .colorScheme
                                                .onSurfaceVariant,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              Material(
                                color: Theme.of(context)
                                    .colorScheme
                                    .surfaceContainerHighest,
                                shape: const CircleBorder(),
                                child: InkWell(
                                  customBorder: const CircleBorder(),
                                  onTap: () => context.go('/profile'),
                                  child: Padding(
                                    padding: const EdgeInsets.all(3),
                                    child: CircleAvatar(
                                      radius: 24,
                                      backgroundColor: Theme.of(context)
                                          .colorScheme
                                          .primaryContainer,
                                      child: Text(
                                        auth.user?.initials ?? 'U',
                                        style: AppTextStyles.labelLarge(
                                          context,
                                          color: Theme.of(context)
                                              .colorScheme
                                              .onSurface,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        AnimatedEntrance(
                          delay: const Duration(milliseconds: 70),
                          child: _FocusCard(
                            remaining:
                                todos.pendingCount + todos.inProgressCount,
                            completed: stats.completed,
                            total: stats.total,
                            completionRate: stats.completionRate,
                          ),
                        ),
                        const SizedBox(height: 26),
                        _sectionTitle(context, 'Categories', () {
                          context.push('/todos');
                        }),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _CategoryCard(
                                label: 'To do',
                                count: todos.pendingCount,
                                icon: Icons.radio_button_unchecked_rounded,
                                color: const Color(0xFFFFB36B),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _CategoryCard(
                                label: 'Ongoing',
                                count: todos.inProgressCount,
                                icon: Icons.timelapse_rounded,
                                color: const Color(0xFF8BB9FF),
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: _CategoryCard(
                                label: 'Done',
                                count: todos.completedCount,
                                icon: Icons.check_circle_outline_rounded,
                                color: const Color(0xFFB7D995),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 26),
                        _sectionTitle(context, 'Ongoing tasks', () {
                          context.push('/todos');
                        }),
                        if (activeTodos.isEmpty)
                          AppEmptyState(
                            icon: Icons.task_alt,
                            title: 'All caught up',
                            subtitle: 'Add a task when you’re ready.',
                            action: Center(
                              child: ConstrainedBox(
                                constraints: const BoxConstraints(
                                  maxWidth: 200,
                                ),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: FilledButton.icon(
                                    onPressed: () =>
                                        context.push('/todos/create'),
                                    label: const Text('Add a task'),
                                    style: FilledButton.styleFrom(
                                      minimumSize: const Size(64, 54),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 20,
                                      ),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                      textStyle: AppTextStyles.buttonMedium(
                                        context,
                                      ),
                                      elevation: 0,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          )
                        else
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: activeTodos
                                .map((t) => TodoItem(todo: t))
                                .toList(),
                          ),
                        const SizedBox(height: 28),

                        _sectionTitle(context, 'Upcoming', () {
                          context.push('/todos');
                        }),
                        if (upcomingTodos.isEmpty)
                          const SizedBox.shrink()
                        else
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: upcomingTodos
                                .map((t) => TodoItem(todo: t))
                                .toList(),
                          ),
                        if (stats.overdue > 0) ...[
                          const SizedBox(height: 12),
                          AppStatCard(
                            title: 'Overdue tasks',
                            value: stats.overdue.toString(),
                            icon: Icons.warning_amber_rounded,
                            color: Theme.of(context).colorScheme.error,
                          ),
                        ],
                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
          ),
        ),
        floatingActionButton: FloatingActionButton(
          onPressed: () => context.push('/todos/create'),
          child: Transform.translate(
            offset: Offset(0, 2),
            child: const FaIcon(FontAwesomeIcons.plus),
          ),
        ),
      ),
    );
  }

  Widget _sectionTitle(
    BuildContext context,
    String title,
    VoidCallback onViewAll,
  ) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: AppTextStyles.headlineSmall(context)
              .copyWith(fontWeight: FontWeight.bold),
        ),
        TextButton(onPressed: onViewAll, child: const Text('View all')),
      ],
    );
  }
}

class _FocusCard extends StatelessWidget {
  const _FocusCard({
    required this.remaining,
    required this.completed,
    required this.total,
    required this.completionRate,
  });

  final int remaining;
  final int completed;
  final int total;
  final double completionRate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: AppColors.primaryGradient,
        borderRadius: BorderRadius.circular(26),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.22),
            blurRadius: 22,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Your daily focus',
                  style: AppTextStyles.headlineSmall(
                    context,
                    color: Colors.white,
                  ),
                ),
              ),
              const Icon(Icons.bolt_rounded, color: Colors.white, size: 24),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            remaining == 0
                ? 'You’re all caught up. Nice work!'
                : '$remaining ${remaining == 1 ? 'task' : 'tasks'} left to tackle',
            style: AppTextStyles.bodyMedium(
              context,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
          const SizedBox(height: 18),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: total == 0 ? 0 : completionRate,
              minHeight: 7,
              backgroundColor: Colors.white.withValues(alpha: 0.28),
              valueColor: const AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '$completed of $total tasks completed',
            style: AppTextStyles.labelSmall(
              context,
              color: Colors.white.withValues(alpha: 0.9),
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryCard extends StatelessWidget {
  const _CategoryCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
  });

  final String label;
  final int count;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 14, 8, 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colorScheme.outlineVariant),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(11),
            ),
            child: Icon(icon, size: 18, color: color),
          ),
          const SizedBox(height: 14),
          Text(
            count.toString(),
            style: AppTextStyles.headlineMedium(
              context,
              color: colorScheme.onSurface,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSmall(
              context,
              color: colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}
