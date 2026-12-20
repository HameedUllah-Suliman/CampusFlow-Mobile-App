import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';

import '../data/dummy_data.dart';
import '../models/assignment_model.dart';
import '../widgets/primary_button.dart';

class AssignmentFormScreen extends StatefulWidget {
  final AssignmentModel? assignment;

  const AssignmentFormScreen({super.key, this.assignment});

  @override
  State<AssignmentFormScreen> createState() => _AssignmentFormScreenState();
}

class _AssignmentFormScreenState extends State<AssignmentFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _titleController;
  late final TextEditingController _descriptionController;

  String? _selectedCourse;
  String _selectedPriority = 'Medium';
  DateTime? _selectedDate;

  bool get isEditing => widget.assignment != null;

  @override
  void initState() {
    super.initState();

    final assignment = widget.assignment;

    _titleController = TextEditingController(text: assignment?.title ?? '');

    _descriptionController = TextEditingController(
      text: assignment?.description ?? '',
    );

    _selectedCourse = assignment?.course;
    _selectedPriority = assignment?.priority ?? 'Medium';
    _selectedDate = assignment?.dueDate;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  String get formattedDate {
    if (_selectedDate == null) {
      return 'Select due date';
    }

    final day = _selectedDate!.day.toString().padLeft(2, '0');
    final month = _selectedDate!.month.toString().padLeft(2, '0');
    final year = _selectedDate!.year;

    return '$day/$month/$year';
  }

  Future<void> _selectDate() async {
    final today = DateTime.now();

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? today,
      firstDate: DateTime(today.year - 1),
      lastDate: DateTime(today.year + 5),
    );

    if (selectedDate != null) {
      setState(() {
        _selectedDate = selectedDate;
      });
    }
  }

  Future<void> _submitForm() async {
    final formIsValid = _formKey.currentState?.validate() ?? false;

    if (!formIsValid) {
      return;
    }

    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a due date.')),
      );
      return;
    }

    final assignment = AssignmentModel(
      id: widget.assignment?.id ?? 0,
      title: _titleController.text.trim(),
      course: _selectedCourse!,
      description: _descriptionController.text.trim(),
      dueDate: _selectedDate!,
      priority: _selectedPriority,
      isCompleted: widget.assignment?.isCompleted ?? false,
    );

    try {
      if (isEditing) {
        await DatabaseHelper.instance.updateAssignment(
          assignment.id,
          assignment.toMap(),
        );
      } else {
        await DatabaseHelper.instance.insertAssignment(assignment.toMap());
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save assignment: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Edit Assignment' : 'Add Assignment'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 700),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEditing
                          ? 'Update assignment information'
                          : 'Create a new assignment',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Complete all required fields below.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 24),

                    // Assignment title
                    TextFormField(
                      controller: _titleController,
                      textInputAction: TextInputAction.next,
                      decoration: const InputDecoration(
                        labelText: 'Assignment title',
                        hintText: 'Example: Flutter UI Assignment',
                        prefixIcon: Icon(Icons.assignment_outlined),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter an assignment title.';
                        }

                        if (value.trim().length < 3) {
                          return 'Title must contain at least 3 characters.';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Course selection
                    DropdownButtonFormField<String>(
                      initialValue: _selectedCourse,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Course',
                        prefixIcon: Icon(Icons.menu_book_outlined),
                      ),
                      items: DummyData.courses.map((course) {
                        return DropdownMenuItem<String>(
                          value: course,
                          child: Text(course, overflow: TextOverflow.ellipsis),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          _selectedCourse = value;
                        });
                      },
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please select a course.';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 16),

                    // Due-date selection
                    InkWell(
                      onTap: _selectDate,
                      borderRadius: BorderRadius.circular(12),
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          labelText: 'Due date',
                          prefixIcon: Icon(Icons.calendar_today_outlined),
                          suffixIcon: Icon(Icons.arrow_drop_down),
                        ),
                        child: Text(formattedDate),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Priority selection
                    DropdownButtonFormField<String>(
                      initialValue: _selectedPriority,
                      decoration: const InputDecoration(
                        labelText: 'Priority',
                        prefixIcon: Icon(Icons.flag_outlined),
                      ),
                      items: const [
                        DropdownMenuItem<String>(
                          value: 'High',
                          child: Text('High'),
                        ),
                        DropdownMenuItem<String>(
                          value: 'Medium',
                          child: Text('Medium'),
                        ),
                        DropdownMenuItem<String>(
                          value: 'Low',
                          child: Text('Low'),
                        ),
                      ],
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            _selectedPriority = value;
                          });
                        }
                      },
                    ),
                    const SizedBox(height: 16),

                    // Description
                    TextFormField(
                      controller: _descriptionController,
                      minLines: 4,
                      maxLines: 6,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Describe the assignment requirements',
                        alignLabelWithHint: true,
                        prefixIcon: Padding(
                          padding: EdgeInsets.only(bottom: 72),
                          child: Icon(Icons.description_outlined),
                        ),
                      ),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Please enter a description.';
                        }

                        if (value.trim().length < 10) {
                          return 'Description must contain at least 10 characters.';
                        }

                        return null;
                      },
                    ),
                    const SizedBox(height: 24),

                    // Add or Update button
                    PrimaryButton(
                      text: isEditing ? 'Update Assignment' : 'Add Assignment',
                      icon: isEditing
                          ? Icons.save_outlined
                          : Icons.add_task_outlined,
                      onPressed: _submitForm,
                    ),
                    const SizedBox(height: 12),

                    // Cancel button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: const Text('Cancel'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
