import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../models/assignment_model.dart';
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
  String searchQuery = '';

  List<AssignmentModel> assignments = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAssignments();
  }

  Future<void> _loadAssignments() async {
    try {
      final records = await DatabaseHelper.instance.getAssignments();

      if (!mounted) return;

      setState(() {
        assignments = records
            .map((record) => AssignmentModel.fromMap(record))
            .toList();

        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Database error: $error')));
    }
  }

  List<AssignmentModel> get filteredAssignments {
    return assignments.where((assignment) {
      final matchesSearch =
          assignment.title.toLowerCase().contains(searchQuery.toLowerCase()) ||
          assignment.course.toLowerCase().contains(searchQuery.toLowerCase());

      bool matchesFilter = true;

      if (selectedFilter == 'Completed') {
        matchesFilter = assignment.isCompleted;
      } else if (selectedFilter == 'Pending') {
        matchesFilter = !assignment.isCompleted;
      }

      return matchesSearch && matchesFilter;
    }).toList();
  }

  Future<void> _openAddForm() async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const AssignmentFormScreen()),
    );

    if (result == true) {
      await _loadAssignments();
    }
  }

  Future<void> _openDetails(AssignmentModel assignment) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AssignmentDetailsScreen(assignment: assignment),
      ),
    );

    await _loadAssignments();
  }

  @override
  Widget build(BuildContext context) {
    final visibleAssignments = filteredAssignments;

    return Scaffold(
      appBar: AppBar(title: const Text('Assignments')),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    decoration: const InputDecoration(
                      hintText: 'Search assignments...',
                      prefixIcon: Icon(Icons.search),
                    ),
                    onChanged: (value) {
                      setState(() {
                        searchQuery = value;
                      });
                    },
                  ),
                ),

                SizedBox(
                  height: 60,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    children: [
                      for (final filter in ['All', 'Pending', 'Completed'])
                        Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: FilterChip(
                            label: Text(filter),
                            selected: selectedFilter == filter,
                            onSelected: (_) {
                              setState(() {
                                selectedFilter = filter;
                              });
                            },
                          ),
                        ),
                    ],
                  ),
                ),

                Expanded(
                  child: isLoading
                      ? const Center(child: CircularProgressIndicator())
                      : visibleAssignments.isEmpty
                      ? const Center(
                          child: Text(
                            'No assignments found.\nTap + to add one.',
                            textAlign: TextAlign.center,
                          ),
                        )
                      : RefreshIndicator(
                          onRefresh: _loadAssignments,
                          child: ListView.builder(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 96),
                            itemCount: visibleAssignments.length,
                            itemBuilder: (context, index) {
                              final assignment = visibleAssignments[index];

                              return AssignmentCard(
                                assignment: assignment,
                                onTap: () => _openDetails(assignment),
                              );
                            },
                          ),
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openAddForm,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
    );
  }
}
