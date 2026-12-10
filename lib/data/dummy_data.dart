import '../models/assignment_model.dart';

class DummyData {
  static final List<AssignmentModel> assignments = [
    AssignmentModel(
      id: 1,
      title: 'Flutter UI Assignment',
      course: 'Mobile Application Development',
      description: 'Create all CampusFlow screens using Flutter widgets and static data.',
      dueDate: DateTime(2026, 12, 10),
      priority: 'High',
    ),
    AssignmentModel(
      id: 2,
      title: 'Network Lab Report',
      course: 'Computer Networks',
      description:
          'Complete the Wireshark report and include all required screenshots.',
      dueDate: DateTime(2026, 12, 12),
      priority: 'Medium',
    ),
    AssignmentModel(
      id: 3,
      title: 'Database ER Diagram',
      course: 'Database Systems',
      description: 'Design an ER diagram and convert the entities into relational tables.',
      dueDate: DateTime(2026, 12, 15),
      priority: 'Medium',
    ),
    AssignmentModel(
      id: 4,
      title: 'Software Testing Quiz',
      course: 'Software Engineering',
      description: 'Prepare black-box, white-box, and unit-testing concepts.',
      dueDate: DateTime(2026, 12, 18),
      priority: 'Low',
      isCompleted: true,
    ),
  ];

  static const List<String> courses = [
    'Mobile Application Development',
    'Computer Networks',
    'Database Systems',
    'Software Engineering',
  ];
}
