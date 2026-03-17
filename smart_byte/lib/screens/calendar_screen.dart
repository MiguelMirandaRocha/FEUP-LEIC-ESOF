import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';

class CalendarBody extends StatelessWidget {
  const CalendarBody({super.key});

  @override
  Widget build(BuildContext context) {
    return const SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _WeeklyPlanner(),
          Divider(thickness: 1, height: 32),
          _MonthlyCalendarSection(),
          SizedBox(height: 32),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Weekly Meal Planner (Image #2 style)
// ─────────────────────────────────────────────

class _WeeklyPlanner extends StatelessWidget {
  const _WeeklyPlanner();

  static const _mealTypes = ['Breakfast', 'Lunch', 'Afternoon Snack', 'Dinner'];
  static const _mealColors = [
    Color(0xFFF9D0CC), // Breakfast  – salmon
    Color(0xFFB8D8D8), // Lunch      – teal
    Color(0xFFFFE4B5), // Aft. Snack – peach
    Color(0xFFB0C4DE), // Dinner     – steel blue
  ];

  static const double _rowHeight = 80.0;
  static const double _headerHeight = 50.0;
  static const double _labelWidth = 92.0;
  static const double _cellWidth = 100.0;

  List<DateTime> _getWeekDays() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    // weekday: Mon=1 … Sun=7  →  days since last Sunday = weekday % 7
    final daysSinceSunday = today.weekday % 7;
    final sunday = today.subtract(Duration(days: daysSinceSunday));
    return List.generate(7, (i) => sunday.add(Duration(days: i)));
  }

  String _dayAbbr(DateTime date) {
    const d = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return d[date.weekday - 1];
  }

  String _monthName(int m) {
    const months = ['January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'];
    return months[m - 1];
  }

  @override
  Widget build(BuildContext context) {
    final days = _getWeekDays();
    final now = DateTime.now();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
          child: Text('${_monthName(now.month)} ${now.year}',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Fixed label column
            SizedBox(
              width: _labelWidth,
              child: Column(
                children: [
                  // Spacer for the day-header row
                  SizedBox(height: _headerHeight),
                  ..._mealTypes.asMap().entries.map(
                        (e) => Container(
                          height: _rowHeight,
                          margin: const EdgeInsets.all(1.5),
                          color: _mealColors[e.key].withOpacity(0.25),
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            e.value,
                            style: const TextStyle(
                                fontSize: 11, fontWeight: FontWeight.w600),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                ],
              ),
            ),
            // Horizontally scrollable day grid
            Expanded(
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: days.map((day) {
                    final isToday = day.year == now.year &&
                        day.month == now.month &&
                        day.day == now.day;
                    return SizedBox(
                      width: _cellWidth,
                      child: Column(
                        children: [
                          // Day header
                          Container(
                            height: _headerHeight,
                            alignment: Alignment.center,
                            margin: const EdgeInsets.symmetric(horizontal: 2),
                            decoration: BoxDecoration(
                              color: isToday
                                  ? Theme.of(context)
                                      .colorScheme
                                      .primaryContainer
                                  : null,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  _dayAbbr(day),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isToday
                                        ? Theme.of(context)
                                            .colorScheme
                                            .primary
                                        : Colors.grey.shade600,
                                  ),
                                ),
                                Text(
                                  '${day.day}',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: isToday
                                        ? Theme.of(context).colorScheme.primary
                                        : null,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Meal cells
                          ..._mealTypes.asMap().entries.map(
                                (e) => _MealCell(
                                  mealType: e.value,
                                  color: _mealColors[e.key],
                                ),
                              ),
                        ],
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _MealCell extends StatelessWidget {
  final String mealType;
  final Color color;

  const _MealCell({required this.mealType, required this.color});

  void _showAddDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Add $mealType'),
        content: const TextField(
          decoration: InputDecoration(
            labelText: 'Meal name',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel')),
          TextButton(
              onPressed: () =>
                  Navigator.pop(ctx), // TODO: Step 2 – save to Firestore
              child: const Text('Add')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _showAddDialog(context),
      child: Container(
        height: _WeeklyPlanner._rowHeight,
        margin: const EdgeInsets.all(1.5),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(6),
        ),
        alignment: Alignment.center,
        child: Icon(Icons.add, color: Colors.black.withOpacity(0.25), size: 22),
      ),
    );
  }
}

// ─────────────────────────────────────────────
//  Monthly Calendar
// ─────────────────────────────────────────────

class _MonthlyCalendarSection extends StatefulWidget {
  const _MonthlyCalendarSection();

  @override
  State<_MonthlyCalendarSection> createState() =>
      _MonthlyCalendarSectionState();
}

class _MonthlyCalendarSectionState extends State<_MonthlyCalendarSection> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text('Calendar',
              style: Theme.of(context)
                  .textTheme
                  .titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold)),
        ),
        TableCalendar(
          firstDay: DateTime.utc(2020, 1, 1),
          lastDay: DateTime.utc(2030, 12, 31),
          focusedDay: _focusedDay,
          calendarFormat: CalendarFormat.month,
          availableCalendarFormats: const {CalendarFormat.month: 'Month'},
          startingDayOfWeek: StartingDayOfWeek.sunday,
          selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
          onDaySelected: (selectedDay, focusedDay) {
            setState(() {
              // Tap again to deselect
              _selectedDay =
                  isSameDay(_selectedDay, selectedDay) ? null : selectedDay;
              _focusedDay = focusedDay;
            });
          },
          onPageChanged: (focusedDay) {
            setState(() => _focusedDay = focusedDay);
          },
          // TODO: Step 3 & 5 – load meals and expiring ingredients from Firestore
          eventLoader: (day) => [],
          calendarBuilders: CalendarBuilders(
            // TODO: Step 3 – replace with real data dots
            markerBuilder: (context, day, events) => const SizedBox.shrink(),
          ),
          calendarStyle: CalendarStyle(
            todayDecoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.4),
              shape: BoxShape.circle,
            ),
            selectedDecoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary,
              shape: BoxShape.circle,
            ),
            outsideDaysVisible: false,
          ),
          headerStyle: const HeaderStyle(
            formatButtonVisible: false,
            titleCentered: true,
          ),
        ),
        // Inline day detail
        if (_selectedDay != null) _DayDetail(day: _selectedDay!),
      ],
    );
  }
}

class _DayDetail extends StatelessWidget {
  final DateTime day;
  const _DayDetail({required this.day});

  static String _monthName(int m) {
    const months = ['January', 'February', 'March', 'April', 'May', 'June',
      'July', 'August', 'September', 'October', 'November', 'December'];
    return months[m - 1];
  }

  @override
  Widget build(BuildContext context) {
    final label = '${_monthName(day.month)} ${day.day}, ${day.year}';
    return AnimatedSize(
      duration: const Duration(milliseconds: 200),
      child: Container(
        margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label,
                style: Theme.of(context)
                    .textTheme
                    .titleMedium
                    ?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            const Text('Meals',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 4),
            // TODO: Step 5 – load meals from Firestore for this day
            Text('No meals planned.',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
            const SizedBox(height: 12),
            const Text('Expiring Ingredients',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 4),
            // TODO: Step 3 – load expiring ingredients for this day
            Text('No expiring ingredients.',
                style: TextStyle(color: Colors.grey.shade500, fontSize: 13)),
          ],
        ),
      ),
    );
  }
}
