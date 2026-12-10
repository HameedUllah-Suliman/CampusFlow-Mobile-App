class AssignmentModel {
  final int id;
  final String title;
  final String course;
  final String description;
  final DateTime dueDate;
  final String priority;
  final bool isCompleted;

  const AssignmentModel({
    required this.id,
    required this.title,
    required this.course,
    required this.description,
    required this.dueDate,
    required this.priority,
    this.isCompleted = false,
  });
}
