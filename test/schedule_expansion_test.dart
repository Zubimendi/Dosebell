import 'package:dosebell/domain/schedule/expand.dart';
import 'package:dosebell/domain/schedule/schedule.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('schedule expansion', () {
    test('daily times expand in UTC across the horizon', () {
      final doses = expandSchedule(
        schedule: const DailySchedule(<String>['08:00', '20:00']),
        fromUtc: DateTime.utc(2026, 12, 3, 12),
        toUtc: DateTime.utc(2026, 12, 5, 23),
        startDate: '2026-12-01',
        timezoneName: 'Africa/Lagos',
      );

      expect(doses.map((dose) => dose.scheduledAtUtc), <DateTime>[
        DateTime.utc(2026, 12, 3, 19),
        DateTime.utc(2026, 12, 4, 7),
        DateTime.utc(2026, 12, 4, 19),
        DateTime.utc(2026, 12, 5, 7),
        DateTime.utc(2026, 12, 5, 19),
      ]);
    });

    test('weekdays only include selected ISO weekdays', () {
      final doses = expandSchedule(
        schedule: const WeekdaysSchedule(<int>{1, 3, 5}, <String>['09:00']),
        fromUtc: DateTime.utc(2026, 12, 1),
        toUtc: DateTime.utc(2026, 12, 7, 23),
        startDate: '2026-12-01',
        timezoneName: 'Africa/Lagos',
      );

      expect(doses.map((dose) => dose.localDateTime), <String>[
        '2026-12-02T09:00',
        '2026-12-04T09:00',
        '2026-12-07T09:00',
      ]);
    });

    test('every N days uses the anchor', () {
      final doses = expandSchedule(
        schedule: const EveryNDaysSchedule(2, '2026-12-01', <String>['07:30']),
        fromUtc: DateTime.utc(2026, 12, 1),
        toUtc: DateTime.utc(2026, 12, 7, 23),
        startDate: '2026-12-01',
        timezoneName: 'Africa/Lagos',
      );

      expect(doses.map((dose) => dose.localDateTime), <String>[
        '2026-12-01T07:30',
        '2026-12-03T07:30',
        '2026-12-05T07:30',
        '2026-12-07T07:30',
      ]);
    });

    test('as-needed schedule creates no automatic doses', () {
      final doses = expandSchedule(
        schedule: const AsNeededSchedule(),
        fromUtc: DateTime.utc(2026, 12, 1),
        toUtc: DateTime.utc(2026, 12, 7),
        startDate: '2026-12-01',
        timezoneName: 'Africa/Lagos',
      );

      expect(doses, isEmpty);
    });

    test('end date is inclusive', () {
      final doses = expandSchedule(
        schedule: const DailySchedule(<String>['08:00']),
        fromUtc: DateTime.utc(2026, 12, 1),
        toUtc: DateTime.utc(2026, 12, 5, 23),
        startDate: '2026-12-01',
        endDate: '2026-12-03',
        timezoneName: 'Africa/Lagos',
      );

      expect(doses, hasLength(3));
    });

    test('New York DST spring gap shifts 02:30 forward', () {
      final doses = expandSchedule(
        schedule: const DailySchedule(<String>['02:30']),
        fromUtc: DateTime.utc(2026, 3, 8, 5),
        toUtc: DateTime.utc(2026, 3, 9, 5),
        startDate: '2026-03-08',
        timezoneName: 'America/New_York',
      );

      expect(doses, hasLength(1));
      expect(doses.single.scheduledAtUtc, DateTime.utc(2026, 3, 8, 7));
    });

    test('New York DST fall overlap uses the earlier instant', () {
      final doses = expandSchedule(
        schedule: const DailySchedule(<String>['01:30']),
        fromUtc: DateTime.utc(2026, 11, 1, 4),
        toUtc: DateTime.utc(2026, 11, 2, 5),
        startDate: '2026-11-01',
        timezoneName: 'America/New_York',
      );

      expect(doses, hasLength(1));
      expect(doses.single.scheduledAtUtc, DateTime.utc(2026, 11, 1, 5, 30));
    });

    test('Lagos schedule uses the fixed UTC offset', () {
      final doses = expandSchedule(
        schedule: const DailySchedule(<String>['08:00']),
        fromUtc: DateTime.utc(2026, 12, 3),
        toUtc: DateTime.utc(2026, 12, 4, 23),
        startDate: '2026-12-03',
        timezoneName: 'Africa/Lagos',
      );

      expect(doses.map((dose) => dose.scheduledAtUtc), <DateTime>[
        DateTime.utc(2026, 12, 3, 7),
        DateTime.utc(2026, 12, 4, 7),
      ]);
    });

    test('leap day schedule expands on February 29', () {
      final doses = expandSchedule(
        schedule: const DailySchedule(<String>['08:00']),
        fromUtc: DateTime.utc(2028, 2, 28),
        toUtc: DateTime.utc(2028, 3, 1, 23),
        startDate: '2028-02-28',
        timezoneName: 'Africa/Lagos',
      );

      expect(doses.map((dose) => dose.localDateTime), <String>[
        '2028-02-28T08:00',
        '2028-02-29T08:00',
        '2028-03-01T08:00',
      ]);
    });

    test('month and year ends remain ordered', () {
      final doses = expandSchedule(
        schedule: const DailySchedule(<String>['12:00']),
        fromUtc: DateTime.utc(2026, 12, 31),
        toUtc: DateTime.utc(2027, 1, 2, 23),
        startDate: '2026-12-31',
        timezoneName: 'Africa/Lagos',
      );

      expect(doses.map((dose) => dose.localDateTime), <String>[
        '2026-12-31T12:00',
        '2027-01-01T12:00',
        '2027-01-02T12:00',
      ]);
    });
  });
}
