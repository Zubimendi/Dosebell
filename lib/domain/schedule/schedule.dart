sealed class DoseSchedule {
  const DoseSchedule();

  factory DoseSchedule.daily(List<String> times) = DailySchedule;
  factory DoseSchedule.weekdays(Set<int> days, List<String> times) =
      WeekdaysSchedule;
  factory DoseSchedule.everyNDays(int n, String anchor, List<String> times) =
      EveryNDaysSchedule;
  const factory DoseSchedule.asNeeded() = AsNeededSchedule;
}

final class DailySchedule extends DoseSchedule {
  const DailySchedule(this.times);

  final List<String> times;
}

final class WeekdaysSchedule extends DoseSchedule {
  const WeekdaysSchedule(this.days, this.times);

  final Set<int> days;
  final List<String> times;
}

final class EveryNDaysSchedule extends DoseSchedule {
  const EveryNDaysSchedule(this.n, this.anchor, this.times);

  final int n;
  final String anchor;
  final List<String> times;
}

final class AsNeededSchedule extends DoseSchedule {
  const AsNeededSchedule();
}
