import 'package:material_ui/material_ui.dart';

import '../data/dummy_data.dart';
import '../widgets/assignment_card.dart';
import 'assignment_details_screen.dart';
import 'assignment_form_screen.dart';

class AssignmentsScreen extends StatefulWidget {
  const AssignmentsScreen({super.key});

  @override
  State<AssignmentsScreen> createState() => _AssignmentsScreenState();
}

class _AssignmentsScreenState extends State<AssignmentsScreen> {
  String selectedFilter = 'All';

  final List<String> filters = ['All', 'Pending', 'Completed'];

  @override
  Widget build(BuildContext context) {
    final assignments = DummyData.assignments.where((assignment) {
      if (selectedFilter == 'Completed') {
        return assignment.isCompleted;
      }

      if (selectedFilter == 'Pending') {
        return !assignment.isCompleted;
      }

      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Assignments')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                SizedBox(
                  height: 64,
                  child: ListView.separated(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    scrollDirection: Axis.horizontal,
                    itemCount: filters.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final filter = filters[index];

                      return FilterChip(
                        label: Text(filter),
                        selected: selectedFilter == filter,
                        onSelected: (_) {
                          setState(() {
                            selectedFilter = filter;
                          });
                        },
                      );
                    },
                  ),
                ),
                Expanded(
                  child: assignments.isEmpty
                      ? const _EmptyAssignments()
                      : ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                          itemCount: assignments.length,
                          itemBuilder: (context, index) {
                            final assignment = assignments[index];

                            return AssignmentCard(
                              assignment: assignment,
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        AssignmentDetailsScreen(
                                          assignment: assignment,
                                        ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AssignmentFormScreen(),
            ),
          );
        },
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }
}

class _EmptyAssignments extends StatelessWidget {
  const _EmptyAssignments();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.assignment_outlined,
              size: 72,
              color: Colors.grey.shade500,
            ),
            const SizedBox(height: 16),
            Text(
              'No assignments found',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            const Text(
              'Try another filter or add a new assignment.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
