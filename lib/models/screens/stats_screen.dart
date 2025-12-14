import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:percent_indicator/percent_indicator.dart';
import '../../services/storage_service.dart';
import '../../utils/date_utils.dart';
import '../../models/task.dart';
import 'package:intl/intl.dart';
import '../../core/app_colors.dart';

class StatsScreen extends StatefulWidget {
  @override
  _StatsScreenState createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final StorageService storage = StorageService();
  Map<String, double> dailyPercents = {}; // yyyy-MM-dd -> percent
  DateTime _focusedDay = DateTime.now();
  final DateTime _firstDay = DateTime(2000, 1, 1);
  final DateTime _lastDay = DateTime(2100, 12, 31);

  @override
  void initState() {
    super.initState();
    _compute();
  }

  Future<void> _compute() async {
    await storage.init();
    final tasks = await storage.getAllTasks();
    final Map<String, List<HabitTask>> byDate = {};
    for (var t in tasks) {
      byDate.putIfAbsent(t.date, () => []).add(t);
    }

    final Map<String, double> dp = {};
    byDate.forEach((date, list) {
      final done = list.where((t) => t.completed).length;
      dp[date] = list.isEmpty ? 0.0 : (done / list.length) * 100;
    });

    setState(() => dailyPercents = dp);
  }

  double _getPercentForDate(DateTime day) {
    final key = dateToYMD(day);
    return dailyPercents.containsKey(key) ? dailyPercents[key]! : 0.0;
  }

  Widget _dayCell(BuildContext context, DateTime day) {
    final percent = _getPercentForDate(day).clamp(0.0, 100.0);
    final usedPercent = day.isAfter(DateTime.now()) ? 0.0 : (percent / 100.0);

    return Center(
      child: CircularPercentIndicator(
        radius: 20,
        lineWidth: 4,
        percent: usedPercent,
        center: Text(
          '${day.day}',
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w600,
            color: AppColors.textPrimary,
          ),
        ),
        progressColor: AppColors.primary,
        backgroundColor: AppColors.softGray,
        circularStrokeCap: CircularStrokeCap.round,
      ),
    );
  }

  double computeMonthlyPercent(DateTime monthDate) {
    final year = monthDate.year;
    final month = monthDate.month;
    final daysInMonth = DateUtils.getDaysInMonth(year, month);

    double sum = 0;
    int count = 0;

    for (int d = 1; d <= daysInMonth; d++) {
      final day = DateTime(year, month, d);
      if (day.isAfter(DateTime.now())) continue;

      final key = dateToYMD(day);
      sum += dailyPercents[key] ?? 0.0;
      count++;
    }

    return count == 0 ? 0.0 : sum / count;
  }

  Future<int> _computePerfectDays() async {
    int count = 0;
    dailyPercents.forEach((k, v) {
      if (v >= 99.999) count++;
    });
    return count;
  }

  @override
  Widget build(BuildContext context) {
    final monthPercent = computeMonthlyPercent(_focusedDay);
    final monthLabel = DateFormat.MMMM().format(_focusedDay);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Stats', style: TextStyle(color: AppColors.textPrimary)),
        backgroundColor: AppColors.background,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TableCalendar(
              firstDay: _firstDay,
              lastDay: _lastDay,
              focusedDay: _focusedDay,
              startingDayOfWeek: StartingDayOfWeek.monday,
              headerStyle: HeaderStyle(
                formatButtonVisible: false,
                titleCentered: true,
                titleTextStyle: TextStyle(
                  color: AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              onPageChanged: (dt) {
                setState(() => _focusedDay = dt);
              },
              calendarBuilders: CalendarBuilders(
                defaultBuilder: (context, day, focusedDay) =>
                    _dayCell(context, day),
                todayBuilder: (context, day, focusedDay) {
                  final percent = _getPercentForDate(day).clamp(0.0, 100.0);
                  final usedPercent = day.isAfter(DateTime.now())
                      ? 0.0
                      : (percent / 100.0);

                  return Center(
                    child: CircularPercentIndicator(
                      radius: 22,
                      lineWidth: 5,
                      percent: usedPercent,
                      center: Text(
                        '${day.day}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      progressColor: AppColors.primary,
                      backgroundColor: AppColors.softGray,
                      circularStrokeCap: CircularStrokeCap.round,
                    ),
                  );
                },
                outsideBuilder: (context, day, focusedDay) =>
                    _dayCell(context, day),
              ),
              calendarStyle: const CalendarStyle(
                outsideDaysVisible: true,
                isTodayHighlighted: true,
              ),
            ),

            const SizedBox(height: 20),

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Column(
                  children: [
                    CircularPercentIndicator(
                      radius: 44,
                      lineWidth: 8,
                      percent: (monthPercent / 100.0).clamp(0.0, 1.0),
                      center: Text(
                        '${monthPercent.toStringAsFixed(0)}%',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      progressColor: AppColors.primary,
                      backgroundColor: AppColors.softGray,
                      circularStrokeCap: CircularStrokeCap.round,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '$monthLabel monthly',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                  ],
                ),
                FutureBuilder<int>(
                  future: _computePerfectDays(),
                  builder: (c, s) {
                    final count = s.hasData ? s.data! : 0;
                    return Column(
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: AppColors.softGray,
                            border: Border.all(
                              color: AppColors.domainProgress, // thin perimeter
                              width: 2,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: Text(
                            '$count',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 28,
                              color: AppColors.primary,
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Perfect days',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ],
            ),

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
