import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../models/assignment_model.dart';
import '../services/study_resources_service.dart';
import 'assignments_screen.dart';

class CoursesScreen extends StatefulWidget {
  const CoursesScreen({super.key});

  @override
  State<CoursesScreen> createState() => _CoursesScreenState();
}

class _CoursesScreenState extends State<CoursesScreen> {
  List<String> courses = [];
  List<String> studyBooks = [];

  bool isLoading = true;
  bool booksLoading = true;

  @override
  void initState() {
    super.initState();
    _loadCourses();
    _loadBooks();
  }

  Future<void> _loadCourses() async {
    try {
      final records = await DatabaseHelper.instance.getAssignments();

      final assignments = records
          .map((record) => AssignmentModel.fromMap(record))
          .toList();

      final savedCourses = assignments
          .map((assignment) => assignment.course)
          .toSet()
          .toList();

      savedCourses.sort();

      if (!mounted) return;

      setState(() {
        courses = savedCourses;
        isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load courses: $error')),
      );
    }
  }

  Future<void> _loadBooks() async {
    final books = await StudyResourcesService.getStudyBooks();

    if (!mounted) return;

    setState(() {
      studyBooks = books;
      booksLoading = false;
    });
  }

  Future<void> _openAssignments() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const AssignmentsScreen(),
      ),
    );

    await _loadCourses();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Courses'),
        actions: [
          IconButton(
            tooltip: 'Refresh courses',
            onPressed: _loadCourses,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 800),
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                Text(
                  'My Courses',
                  style: Theme.of(context)
                      .textTheme
                      .headlineSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 16),

                if (isLoading)
                  const Center(
                    child: CircularProgressIndicator(),
                  )
                else if (courses.isEmpty)
                  const Card(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No courses found. Add an assignment '
                            'to display its course here.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                else
                  ...courses.map(
                        (course) => Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.menu_book_outlined,
                        ),
                        title: Text(course),
                        subtitle: const Text(
                          'View saved assignments',
                        ),
                        trailing: const Icon(
                          Icons.chevron_right,
                        ),
                        onTap: _openAssignments,
                      ),
                    ),
                  ),

                const SizedBox(height: 32),

                Text(
                  'Recommended Study Books',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 8),

                const Text(
                  'Book suggestions from Open Library. '
                      'Offline suggestions appear if the API is unavailable.',
                ),

                const SizedBox(height: 16),

                if (booksLoading)
                  const Center(
                    child: CircularProgressIndicator(),
                  )
                else
                  ...studyBooks.map(
                        (book) => Card(
                      child: ListTile(
                        leading: const Icon(
                          Icons.auto_stories_outlined,
                        ),
                        title: Text(book),
                      ),
                    ),
                  ),

                const SizedBox(height: 12),

                OutlinedButton.icon(
                  onPressed: () {
                    setState(() {
                      booksLoading = true;
                    });

                    _loadBooks();
                  },
                  icon: const Icon(Icons.refresh),
                  label: const Text('Refresh Suggestions'),
                ),

                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }
}