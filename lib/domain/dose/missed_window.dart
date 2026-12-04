Duration missedWindow({
  required Duration preference,
  required DateTime scheduledAt,
  required DateTime? nextScheduledAt,
}) {
  if (nextScheduledAt == null) {
    return preference;
  }
  final untilNext = nextScheduledAt.difference(scheduledAt);
  if (untilNext.isNegative) {
    return preference;
  }
  return untilNext < preference ? untilNext : preference;
}

bool isDoseMissed({
  required DateTime scheduledAt,
  required DateTime? snoozedUntil,
  required DateTime now,
  required Duration missedWindowDuration,
}) {
  final alertAnchor = snoozedUntil ?? scheduledAt;
  return now.isAfter(alertAnchor.add(missedWindowDuration));
}
