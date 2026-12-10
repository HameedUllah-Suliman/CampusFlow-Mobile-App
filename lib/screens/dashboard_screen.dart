import 'package:material_ui/material_ui.dart';

import '../data/dummy_data.dart';
import '../widgets/assignment_card.dart';
import 'assignment_details_screen.dart';
import 'assignments_screen.dart';
import 'courses_screen.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final pendingAssignments = DummyData.assignments
        .where((assignment) => !assignment.isCompleted)
        .toList();

    final completedCount = DummyData.assignments
        .where((assignment) => assignment.isCompleted)
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CampusFlow'),
        actions: [
          IconButton(
            tooltip: 'Notifications',
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('No new notifications in this UI demo.'),
                ),
              );
            },
            icon: const Icon(Icons.notifications_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'Welcome back!',
                  style: Theme.of(context).textTheme.headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  'Here is your current study overview.',
                  style: Theme.of(context).textTheme.bodyLarge,
                ),
                const SizedBox(height: 24),

                // Summary cards
                LayoutBuilder(
                  builder: (context, constraints) {
                    final useRow = constraints.maxWidth >= 600;

                    final cards = [
                      _SummaryCard(
                        title: 'Pending',
                        value: pendingAssignments.length.toString(),
                        icon: Icons.pending_actions_outlined,
                        color: Colors.orange,
                      ),
                      _SummaryCard(
                        title: 'Completed',
                        value: completedCount.toString(),
                        icon: Icons.task_alt_outlined,
                        color: Colors.green,
                      ),
                      _SummaryCard(
                        title: 'Courses',
                        value: DummyData.courses.length.toString(),
                        icon: Icons.menu_book_outlined,
                        color: Theme.of(context).colorScheme.secondary,
                      ),
                    ];

                    if (useRow) {
                      return Row(
                        children: [
                          for (
                            int index = 0;
                            index < cards.length;
                            index++
                          ) ...[
                            Expanded(child: cards[index]),
                            if (index < cards.length - 1)
                              const SizedBox(width: 12),
                          ],
                        ],
                      );
                    }

                    return Column(
                      children: [
                        for (int index = 0; index < cards.length; index++) ...[
                          cards[index],
                          if (index < cards.length - 1)
                            const SizedBox(height: 12),
                        ],
                      ],
                    );
                  },
                ),

                const SizedBox(height: 28),

                // Quick actions
                Text(
                  'Quick Actions',
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: _QuickActionButton(
                        label: 'Assignments',
                        icon: Icons.assignment_outlined,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const AssignmentsScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _QuickActionButton(
                        label: 'Courses',
                        icon: Icons.school_outlined,
                        onTap: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const CoursesScreen(),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // Upcoming assignments heading
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Upcoming Assignments',
                        style: Theme.of(context).textTheme.titleLarge
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                    TextButton(
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => const AssignmentsScreen(),
                          ),
                        );
                      },
                      child: const Text('View all'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Upcoming assignments
                if (pendingAssignments.isEmpty)
                  const _DashboardEmptyState()
                else
                  ...pendingAssignments
                      .take(3)
                      .map(
                        (assignment) => AssignmentCard(
                          assignment: assignment,
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => AssignmentDetailsScreen(
                                  assignment: assignment,
                                ),
                              ),
                            );
                          },
                        ),
                      ),

                const SizedBox(height: 80),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    value,
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  Text(title, style: Theme.of(context).textTheme.bodyMedium),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final String label;
  final IconData icon;
  final VoidCallback onTap;

  const _QuickActionButton({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        constraints: const BoxConstraints(minHeight: 88),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: Theme.of(context).colorScheme.primary
                .withValues(alpha: 0.20),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 8),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardEmptyState extends StatelessWidget {
  const _DashboardEmptyState();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(Icons.task_alt, size: 56, color: Colors.green.shade600),
            const SizedBox(height: 12),
            Text(
              'No pending assignments',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'All your current assignments are completed.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
