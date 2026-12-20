import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../models/assignment_model.dart';
import '../widgets/primary_button.dart';
import '../widgets/status_chip.dart';
import 'assignment_form_screen.dart';

class AssignmentDetailsScreen extends StatefulWidget {
  final AssignmentModel assignment;

  const AssignmentDetailsScreen({super.key, required this.assignment});

  @override
  State<AssignmentDetailsScreen> createState() =>
      _AssignmentDetailsScreenState();
}

class _AssignmentDetailsScreenState extends State<AssignmentDetailsScreen> {
  late AssignmentModel assignment;
  bool isBusy = false;

  @override
  void initState() {
    super.initState();
    assignment = widget.assignment;
  }

  String get formattedDate {
    final day = assignment.dueDate.day.toString().padLeft(2, '0');
    final month = assignment.dueDate.month.toString().padLeft(2, '0');

    return '$day/$month/${assignment.dueDate.year}';
  }

  Future<void> _refreshAssignment() async {
    final record = await DatabaseHelper.instance.getAssignmentById(
      assignment.id,
    );

    if (!mounted) return;

    if (record == null) {
      Navigator.pop(context, true);
      return;
    }

    setState(() {
      assignment = AssignmentModel.fromMap(record);
    });
  }

  Future<void> _editAssignment() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AssignmentFormScreen(assignment: assignment),
      ),
    );

    if (result == true) {
      await _refreshAssignment();
    }
  }

  Future<void> _toggleCompleted() async {
    setState(() {
      isBusy = true;
    });

    try {
      final updated = assignment.copyWith(isCompleted: !assignment.isCompleted);

      await DatabaseHelper.instance.updateAssignment(
        updated.id,
        updated.toMap(),
      );

      if (!mounted) return;

      setState(() {
        assignment = updated;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            assignment.isCompleted
                ? 'Assignment marked as completed.'
                : 'Assignment marked as pending.',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not update assignment: $error')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isBusy = false;
        });
      }
    }
  }

  Future<void> _deleteAssignment() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Assignment'),
        content: const Text(
          'Are you sure you want to delete this assignment? '
          'This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    setState(() {
      isBusy = true;
    });

    try {
      await DatabaseHelper.instance.deleteAssignment(assignment.id);

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not delete assignment: $error')),
      );

      setState(() {
        isBusy = false;
      });
    }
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
                    onPressed: isBusy ? () {} : _editAssignment,
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: isBusy ? null : _toggleCompleted,
                      icon: Icon(
                        assignment.isCompleted
                            ? Icons.undo_outlined
                            : Icons.check_circle_outline,
                      ),
                      label: Text(
                        assignment.isCompleted
                            ? 'Mark as Pending'
                            : 'Mark as Completed',
                      ),
                    ),
                  ),

                  const SizedBox(height: 12),

                  SizedBox(
                    width: double.infinity,
                    height: 48,
                    child: OutlinedButton.icon(
                      onPressed: isBusy ? null : _deleteAssignment,
                      icon: const Icon(Icons.delete_outline, color: Colors.red),
                      label: const Text(
                        'Delete Assignment',
                        style: TextStyle(color: Colors.red),
                      ),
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
