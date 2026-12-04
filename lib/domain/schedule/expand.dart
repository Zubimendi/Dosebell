import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import 'schedule.dart';

final class PlannedDose {
  const PlannedDose({
    required this.scheduledAtUtc,
    required this.localDateTime,
  });

  final DateTime scheduledAtUtc;
  final String localDateTime;
}

List<PlannedDose> expandSchedule({
  required DoseSchedule schedule,
  required DateTime fromUtc,
  required DateTime toUtc,
  required String startDate,
  String? endDate,
  required String timezoneName,
}) {
  tz_data.initializeTimeZones();
  final location = tz.getLocation(timezoneName);
  final from = tz.TZDateTime.from(fromUtc, location);
  final to = tz.TZDateTime.from(toUtc, location);
  final horizonStart = DateTime(from.year, from.month, from.day);
  final horizonEnd = DateTime(to.year, to.month, to.day);
  final boundedStart = DateTime.parse('${startDate}T00:00:00');
  final boundedEnd = endDate == null
      ? horizonEnd
      : DateTime.parse('${endDate}T00:00:00');
  final first = horizonStart.isAfter(boundedStart)
      ? horizonStart
      : boundedStart;
  final last = horizonEnd.isBefore(boundedEnd) ? horizonEnd : boundedEnd;

  if (schedule is AsNeededSchedule || first.isAfter(last)) {
    return const <PlannedDose>[];
  }

  final candidates = <PlannedDose>[];
  for (
    var day = first;
    !day.isAfter(last);
    day = day.add(const Duration(days: 1))
  ) {
    final times = switch (schedule) {
      DailySchedule(:final times) => times,
      WeekdaysSchedule(:final days, :final times) =>
        days.contains(day.weekday) ? times : const <String>[],
      EveryNDaysSchedule(:final n, :final anchor, :final times) =>
        (day.difference(DateTime.parse(anchor)).inDays % n == 0)
            ? times
            : const <String>[],
      AsNeededSchedule() => const <String>[],
    };

    for (final time in times) {
      final parts = time.split(':');
      if (parts.length != 2) {
        throw ArgumentError.value(time, 'time', 'Expected HH:mm');
      }
      final hour = int.parse(parts[0]);
      final minute = int.parse(parts[1]);
      if (hour < 0 || hour > 23 || minute < 0 || minute > 59) {
        throw ArgumentError.value(time, 'time', 'Expected HH:mm');
      }

      final requestedWall = DateTime.utc(
        day.year,
        day.month,
        day.day,
        hour,
        minute,
      );
      var instant = tz.TZDateTime(
        location,
        requestedWall.year,
        requestedWall.month,
        requestedWall.day,
        requestedWall.hour,
        requestedWall.minute,
      );

      for (var shift = 0; shift <= 180; shift++) {
        final probeWall = requestedWall.add(Duration(minutes: shift));
        final probe = tz.TZDateTime(
          location,
          probeWall.year,
          probeWall.month,
          probeWall.day,
          probeWall.hour,
          probeWall.minute,
        );
        final converted = tz.TZDateTime.from(probe.toUtc(), location);

        if (converted.year == probeWall.year &&
            converted.month == probeWall.month &&
            converted.day == probeWall.day &&
            converted.hour == probeWall.hour &&
            converted.minute == probeWall.minute) {
          instant = probe;
          break;
        }
      }

      final utc = instant.toUtc();
      if (utc.isBefore(fromUtc) || utc.isAfter(toUtc)) {
        continue;
      }

      candidates.add(
        PlannedDose(
          scheduledAtUtc: utc,
          localDateTime:
              '${day.year.toString().padLeft(4, '0')}-${day.month.toString().padLeft(2, '0')}-${day.day.toString().padLeft(2, '0')}T$time',
        ),
      );
    }
  }

  candidates.sort((a, b) => a.scheduledAtUtc.compareTo(b.scheduledAtUtc));
  return candidates;
}
