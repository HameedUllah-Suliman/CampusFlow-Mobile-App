import 'package:material_ui/material_ui.dart';

import '../models/assignment_model.dart';
import '../widgets/primary_button.dart';
import '../widgets/status_chip.dart';
import 'assignment_form_screen.dart';

class AssignmentDetailsScreen extends StatelessWidget {
  final AssignmentModel assignment;

  const AssignmentDetailsScreen({super.key, required this.assignment});

  String get formattedDate {
    final day = assignment.dueDate.day.toString().padLeft(2, '0');
    final month = assignment.dueDate.month.toString().padLeft(2, '0');

    return '$day/$month/${assignment.dueDate.year}';
  }

  @override
  Widget build(BuildContext context) {
    final status = assignment.isCompleted ? 'Completed' : assignment.priority;

    return Scaffold(
      appBar: AppBar(title: const Text('Assignment Details')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                child: Text(
                                  assignment.title,
                                  style: Theme.of(context)
                                      .textTheme
                                      .headlineSmall
                                      ?.copyWith(fontWeight: FontWeight.bold),
                                ),
                              ),
                              const SizedBox(width: 12),
                              StatusChip(status: status),
                            ],
                          ),
                          const SizedBox(height: 24),
                          _DetailRow(
                            icon: Icons.menu_book_outlined,
                            label: 'Course',
                            value: assignment.course,
                          ),
                          const SizedBox(height: 16),
                          _DetailRow(
                            icon: Icons.calendar_today_outlined,
                            label: 'Due date',
                            value: formattedDate,
                          ),
                          const SizedBox(height: 16),
                          _DetailRow(
                            icon: Icons.flag_outlined,
                            label: 'Priority',
                            value: assignment.priority,
                          ),
                          const Divider(height: 40),
                          Text(
                            'Description',
                            style: Theme.of(context).textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            assignment.description,
                            style: Theme.of(context).textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  PrimaryButton(
                    text: 'Edit Assignment',
                    icon: Icons.edit_outlined,
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              AssignmentFormScreen(assignment: assignment),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Assignment marked as completed for this demo.',
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Mark as Completed'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _DetailRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: Theme.of(context).colorScheme.secondary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: Theme.of(context).textTheme.bodySmall),
              const SizedBox(height: 2),
              Text(
                value,
                style: Theme.of(context).textTheme.bodyLarge
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
