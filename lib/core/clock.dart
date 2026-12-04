abstract interface class Clock {
  DateTime nowUtc();
  DateTime nowIn(String timeZoneName);
}

class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime nowUtc() => DateTime.now().toUtc();

  @override
  DateTime nowIn(String timeZoneName) {
    // Reserved for timezone conversion through the timezone database at T4.
    return nowUtc();
  }
}

class FixedClock implements Clock {
  const FixedClock(this.valueUtc);

  final DateTime valueUtc;

  @override
  DateTime nowUtc() => valueUtc.toUtc();

  @override
  DateTime nowIn(String timeZoneName) => valueUtc.toUtc();
}
