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

  // Convert assignment object into SQLite data
  Map<String, dynamic> toMap() {
    return {
      'id': id == 0 ? null : id,
      'title': title,
      'course': course,
      'description': description,
      'dueDate': dueDate.toIso8601String(),
      'priority': priority,
      'isCompleted': isCompleted ? 1 : 0,
    };
  }

  // Convert SQLite data into an assignment object
  factory AssignmentModel.fromMap(Map<String, dynamic> map) {
    return AssignmentModel(
      id: map['id'] as int,
      title: map['title'] as String,
      course: map['course'] as String,
      description: map['description'] as String,
      dueDate: DateTime.parse(map['dueDate'] as String),
      priority: map['priority'] as String,
      isCompleted: (map['isCompleted'] as int) == 1,
    );
  }

  // Create an updated copy of an assignment
  AssignmentModel copyWith({
    int? id,
    String? title,
    String? course,
    String? description,
    DateTime? dueDate,
    String? priority,
    bool? isCompleted,
  }) {
    return AssignmentModel(
      id: id ?? this.id,
      title: title ?? this.title,
      course: course ?? this.course,
      description: description ?? this.description,
      dueDate: dueDate ?? this.dueDate,
      priority: priority ?? this.priority,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }
}
