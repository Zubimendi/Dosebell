import 'package:dosebell/core/clock.dart';
import 'package:dosebell/core/errors.dart';
import 'package:dosebell/core/ids.dart';
import 'package:dosebell/core/result.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('FixedClock', () {
    test('returns a UTC value for injected time', () {
      final clock = FixedClock(DateTime.utc(2026, 12, 3, 12));

      expect(clock.nowUtc(), DateTime.utc(2026, 12, 3, 12));
    });
  });

  group('IDs', () {
    test(
      'dose IDs are deterministic and 15 lowercase alphanumeric characters',
      () {
        const medicationId = 'medication12345';
        const scheduledMillis = 1764756000000;

        final first = DosebellIds.doseId(medicationId, scheduledMillis);
        final second = DosebellIds.doseId(medicationId, scheduledMillis);

        expect(first, second);
        expect(first, matches(RegExp(r'^[a-z0-9]{15}$')));
      },
    );

    test('notification IDs remain in the 31-bit range', () {
      final first = DosebellIds.notificationId('dose12345678901', 'main');

      expect(first, inInclusiveRange(1, DosebellIds.notificationIdLimit));
    });
  });

  test('Result exposes typed success and error values', () {
    const Result<int, AppError> result = Ok<int, AppError>(42);

    expect(result.when(ok: (value) => value, err: (_) => -1), 42);
  });
}
