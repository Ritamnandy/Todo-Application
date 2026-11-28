import 'package:material_ui/material_ui.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:go_router/go_router.dart';
import 'package:client/app/theme/app_text_styles.dart';
import 'package:client/core/widgets/app_stat_card.dart';
import 'package:client/core/widgets/app_empty_state.dart';
import 'package:client/core/widgets/animated_entrance.dart';
import 'package:client/features/auth/providers/auth_provider.dart';
import 'package:client/features/home/providers/home_provider.dart';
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
    final todayTodos = todos.todos.where((t) => t.isDueToday).toList();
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
                        // Header
                        AnimatedEntrance(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                '${_greeting()}, $userName',
                                style: AppTextStyles.headlineLarge(context),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${_formatDate(DateTime.now())} • Stay productive',
                                style: AppTextStyles.bodyMedium(context)
                                    .copyWith(
                                      color: Theme.of(context)
                                          .colorScheme
                                          .onSurfaceVariant,
                                    ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 24),
                        AnimatedEntrance(
                          delay: const Duration(milliseconds: 70),
                          child: GridView.count(
                            crossAxisCount: 2,
                            crossAxisSpacing: 12,
                            mainAxisSpacing: 12,
                            childAspectRatio: 1.15,
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            children: [
                              AppStatCard(
                                title: 'Total tasks',
                                value: stats.total.toString(),
                                icon: Icons.task_alt,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              AppStatCard(
                                title: 'Completed',
                                value: stats.completed.toString(),
                                subtitle:
                                    '${stats.completionRate.toStringAsFixed(0)}%',
                                icon: Icons.check_circle,
                                color: const Color(0xFF10B981),
                              ),
                              AppStatCard(
                                title: 'Pending',
                                value: stats.pending.toString(),
                                icon: Icons.pending,
                                color: const Color(0xFFF59E0B),
                              ),
                              AppStatCard(
                                title: 'Overdue',
                                value: stats.overdue.toString(),
                                icon: Icons.warning,
                                color: const Color(0xFFEF4444),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 28),

                        // Today's tasks
                        _sectionTitle(context, "Today's tasks", () {
                          context.push('/todos');
                        }),
                        if (todayTodos.isEmpty)
                          AppEmptyState(
                            icon: Icons.event_busy,
                            title: 'No tasks due today',
                            subtitle: "Great job! Everything is up to date.",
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
                            children: todayTodos
                                .map((t) => TodoItem(todo: t))
                                .toList(),
                          ),
                        const SizedBox(height: 28),

                        // Upcoming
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

  String _formatDate(DateTime date) {
    return '${_dayName(date)}, ${_monthName(date)} ${date.day}, ${date.year}';
  }

  String _dayName(DateTime date) {
    const names = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return names[date.weekday - 1];
  }

  String _monthName(DateTime date) {
    const names = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return names[date.month - 1];
  }
}
