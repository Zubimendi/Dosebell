import 'package:dosebell/core/result.dart';
import 'package:dosebell/domain/dose/dose.dart';
import 'package:dosebell/domain/dose/missed_window.dart';
import 'package:dosebell/domain/dose/state_machine.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const machine = DoseStateMachine();
  final now = DateTime.utc(2026, 12, 4, 12);

  Dose pending() => Dose(
    id: 'dose00000000001',
    medicationId: 'med000000000001',
    scheduledAt: now.subtract(const Duration(hours: 1)),
    status: DoseStatus.pending,
    amountHundredths: 100,
  );

  test('pending can be taken, skipped, snoozed, or missed', () {
    expect(
      machine.transition(
        dose: pending(),
        transition: DoseTransition.take,
        now: now,
      ),
      isA<Ok<Dose, dynamic>>(),
    );
    expect(
      machine.transition(
        dose: pending(),
        transition: DoseTransition.skip,
        now: now,
      ),
      isA<Ok<Dose, dynamic>>(),
    );
    expect(
      machine.transition(
        dose: pending(),
        transition: DoseTransition.snooze,
        now: now,
        snoozedUntil: now.add(const Duration(minutes: 30)),
      ),
      isA<Ok<Dose, dynamic>>(),
    );
    expect(
      machine.transition(
        dose: pending(),
        transition: DoseTransition.miss,
        now: now,
      ),
      isA<Ok<Dose, dynamic>>(),
    );
  });

  test('taken requires takenAt no later than now', () {
    final future = machine.transition(
      dose: pending(),
      transition: DoseTransition.take,
      now: now,
      takenAt: now.add(const Duration(seconds: 1)),
    );
    expect(future, isA<Err<Dose, dynamic>>());
  });

  test('repeating taken and missed is a no-op', () {
    final taken = machine
        .transition(dose: pending(), transition: DoseTransition.take, now: now)
        .when(ok: (dose) => dose, err: (_) => pending());
    final repeated = machine.transition(
      dose: taken,
      transition: DoseTransition.take,
      now: now,
    );
    expect(
      repeated.when(ok: (dose) => dose, err: (_) => pending()).status,
      DoseStatus.taken,
    );

    final missed = machine
        .transition(dose: pending(), transition: DoseTransition.miss, now: now)
        .when(ok: (dose) => dose, err: (_) => pending());
    expect(
      machine
          .transition(dose: missed, transition: DoseTransition.miss, now: now)
          .when(ok: (dose) => dose, err: (_) => pending())
          .status,
      DoseStatus.missed,
    );
  });

  test('undo taken skipped and missed returns to pending', () {
    for (final status in <DoseStatus>[
      DoseStatus.taken,
      DoseStatus.skipped,
      DoseStatus.missed,
    ]) {
      final dose = Dose(
        id: 'dose00000000001',
        medicationId: 'med000000000001',
        scheduledAt: now,
        status: status,
        amountHundredths: 100,
      );
      final result = machine.transition(
        dose: dose,
        transition: DoseTransition.undo,
        now: now,
      );
      expect(
        result.when(
          ok: (value) => value.status,
          err: (_) => DoseStatus.pending,
        ),
        DoseStatus.pending,
      );
    }
  });

  test('missed window is bounded by next dose and preference', () {
    expect(
      missedWindow(
        preference: const Duration(hours: 4),
        scheduledAt: now,
        nextScheduledAt: now.add(const Duration(hours: 2)),
      ),
      const Duration(hours: 2),
    );
  });
}
