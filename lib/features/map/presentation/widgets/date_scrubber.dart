import 'package:flutter/material.dart';

class DekadDropdown extends StatelessWidget {
  final DateTime minDate;
  final DateTime maxDate;
  final DateTime selectedDate;
  final ValueChanged<DateTime> onChanged;
  final bool isRefreshing;

  const DekadDropdown({
    super.key,
    required this.minDate,
    required this.maxDate,
    required this.selectedDate,
    required this.onChanged,
    this.isRefreshing = false,
  });

  List<int> get _years {
    final years = <int>[];
    for (int y = maxDate.year; y >= minDate.year; y--) {
      years.add(y);
    }
    return years;
  }

  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.all(12),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).dividerColor.withValues(alpha: 0.15),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Icon(Icons.calendar_today_outlined,
                  size: 18, color: Theme.of(context).colorScheme.primary),
              const SizedBox(width: 12),
              Expanded(
                child: Row(
                  children: [
                    // Month selector
                    Expanded(
                      flex: 2,
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: selectedDate.month,
                          isExpanded: true,
                          items: List.generate(12, (i) => i + 1).map((m) {
                            return DropdownMenuItem<int>(
                              value: m,
                              child: Text(_months[m - 1]),
                            );
                          }).toList(),
                          onChanged: (m) {
                            if (m == null) return;
                            final year = selectedDate.year;
                            final day = _clampDay(year, m, selectedDate.day);
                            onChanged(DateTime(year, m, day));
                          },
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    // Year selector
                    Expanded(
                      flex: 3,
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int>(
                          value: selectedDate.year,
                          isExpanded: true,
                          items: _years.map((y) {
                            final isMax = y == maxDate.year;
                            return DropdownMenuItem<int>(
                              value: y,
                              child: Text(isMax ? '$y (Latest)' : '$y'),
                            );
                          }).toList(),
                          onChanged: (y) {
                            if (y == null) return;
                            if (y == maxDate.year) {
                              onChanged(maxDate);
                              return;
                            }
                            final month = selectedDate.month;
                            final day = _clampDay(y, month, selectedDate.day);
                            final candidate = DateTime(y, month, day);
                            if (candidate.isBefore(minDate)) {
                              onChanged(DateTime(y, 1, 1));
                            } else if (candidate.isAfter(maxDate)) {
                              onChanged(DateTime(y, 12, 1));
                            } else {
                              onChanged(candidate);
                            }
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (isRefreshing)
                const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            'Showing dekad: ${selectedDate.day}/${selectedDate.month}/${selectedDate.year}',
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }

  int _clampDay(int year, int month, int day) {
    // Clamp day to valid range for the month (1–28/29/30/31)
    const daysInMonth = [31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31];
    int maxDay = daysInMonth[month - 1];
    // Leap year check
    if (month == 2 && ((year % 4 == 0 && year % 100 != 0) || year % 400 == 0)) {
      maxDay = 29;
    }
    return day > maxDay ? maxDay : day;
  }
}
