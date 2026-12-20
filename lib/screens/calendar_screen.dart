import 'package:material_ui/material_ui.dart';

import '../database/database_helper.dart';
import '../models/assignment_model.dart';
import '../widgets/assignment_card.dart';
import 'assignment_details_screen.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _selectedDate = DateTime.now();
  DateTime _displayedMonth = DateTime(
    DateTime.now().year,
    DateTime.now().month,
  );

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

  bool _sameDay(DateTime first, DateTime second) {
    return first.year == second.year &&
        first.month == second.month &&
        first.day == second.day;
  }

  List<AssignmentModel> get selectedAssignments {
    return assignments.where((assignment) {
      return _sameDay(assignment.dueDate, _selectedDate);
    }).toList();
  }

  String get monthTitle {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${months[_displayedMonth.month - 1]} '
        '${_displayedMonth.year}';
  }

  void _previousMonth() {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month - 1,
      );
    });
  }

  void _nextMonth() {
    setState(() {
      _displayedMonth = DateTime(
        _displayedMonth.year,
        _displayedMonth.month + 1,
      );
    });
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
    final firstDay = DateTime(_displayedMonth.year, _displayedMonth.month, 1);

    final daysInMonth = DateTime(
      _displayedMonth.year,
      _displayedMonth.month + 1,
      0,
    ).day;

    final leadingEmptyDays = firstDay.weekday % 7;
    final totalCells = leadingEmptyDays + daysInMonth;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Calendar'),
        actions: [
          IconButton(
            tooltip: 'Refresh calendar',
            onPressed: _loadAssignments,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 900),
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : RefreshIndicator(
                    onRefresh: _loadAssignments,
                    child: ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        Card(
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    IconButton(
                                      tooltip: 'Previous month',
                                      onPressed: _previousMonth,
                                      icon: const Icon(Icons.chevron_left),
                                    ),
                                    Expanded(
                                      child: Text(
                                        monthTitle,
                                        textAlign: TextAlign.center,
                                        style: Theme.of(context)
                                            .textTheme
                                            .titleLarge
                                            ?.copyWith(
                                              fontWeight: FontWeight.bold,
                                            ),
                                      ),
                                    ),
                                    IconButton(
                                      tooltip: 'Next month',
                                      onPressed: _nextMonth,
                                      icon: const Icon(Icons.chevron_right),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                const Row(
                                  children: [
                                    _WeekdayLabel('Sun'),
                                    _WeekdayLabel('Mon'),
                                    _WeekdayLabel('Tue'),
                                    _WeekdayLabel('Wed'),
                                    _WeekdayLabel('Thu'),
                                    _WeekdayLabel('Fri'),
                                    _WeekdayLabel('Sat'),
                                  ],
                                ),

                                const SizedBox(height: 8),

                                GridView.builder(
                                  shrinkWrap: true,
                                  physics: const NeverScrollableScrollPhysics(),
                                  gridDelegate:
                                      const SliverGridDelegateWithFixedCrossAxisCount(
                                        crossAxisCount: 7,
                                        mainAxisSpacing: 4,
                                        crossAxisSpacing: 4,
                                      ),
                                  itemCount: totalCells,
                                  itemBuilder: (context, index) {
                                    if (index < leadingEmptyDays) {
                                      return const SizedBox.shrink();
                                    }

                                    final day = index - leadingEmptyDays + 1;

                                    final date = DateTime(
                                      _displayedMonth.year,
                                      _displayedMonth.month,
                                      day,
                                    );

                                    final isSelected = _sameDay(
                                      date,
                                      _selectedDate,
                                    );

                                    final hasAssignment = assignments.any(
                                      (assignment) =>
                                          _sameDay(assignment.dueDate, date),
                                    );

                                    return _CalendarDay(
                                      day: day,
                                      isSelected: isSelected,
                                      hasAssignment: hasAssignment,
                                      onTap: () {
                                        setState(() {
                                          _selectedDate = date;
                                        });
                                      },
                                    );
                                  },
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 24),

                        Text(
                          'Assignments on '
                          '${_selectedDate.day}/${_selectedDate.month}/'
                          '${_selectedDate.year}',
                          style: Theme.of(context).textTheme.titleLarge
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),

                        const SizedBox(height: 12),

                        if (selectedAssignments.isEmpty)
                          const _CalendarEmptyState()
                        else
                          ...selectedAssignments.map(
                            (assignment) => AssignmentCard(
                              assignment: assignment,
                              onTap: () => _openDetails(assignment),
                            ),
                          ),

                        const SizedBox(height: 80),
                      ],
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

class _WeekdayLabel extends StatelessWidget {
  final String text;

  const _WeekdayLabel(this.text);

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.labelSmall
            ?.copyWith(fontWeight: FontWeight.bold),
      ),
    );
  }
}

class _CalendarDay extends StatelessWidget {
  final int day;
  final bool isSelected;
  final bool hasAssignment;
  final VoidCallback onTap;

  const _CalendarDay({
    required this.day,
    required this.isSelected,
    required this.hasAssignment,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final primary = Theme.of(context).colorScheme.primary;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        constraints: const BoxConstraints(minHeight: 48, minWidth: 48),
        decoration: BoxDecoration(
          color: isSelected ? primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected ? primary : Colors.grey.withValues(alpha: 0.25),
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Text(
              '$day',
              style: TextStyle(
                color: isSelected ? Colors.white : null,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
            if (hasAssignment)
              Positioned(
                bottom: 4,
                child: Container(
                  width: 5,
                  height: 5,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Colors.white
                        : Theme.of(context).colorScheme.secondary,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _CalendarEmptyState extends StatelessWidget {
  const _CalendarEmptyState();

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Icon(
              Icons.event_available_outlined,
              size: 54,
              color: Colors.grey.shade500,
            ),
            const SizedBox(height: 12),
            Text(
              'No assignments on this date',
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Select a date marked with a dot.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
