enum AppErrorKind {
  network,
  transient,
  auth,
  forbidden,
  validation,
  conflict,
  notFound,
  local,
  platform,
  unknown,
}

enum AppErrorSubtype {
  permissionDenied,
  exactAlarmUnavailable,
  schedulerFailed,
  none,
}

final class AppError {
  const AppError(this.kind, {this.subtype = AppErrorSubtype.none});

  final AppErrorKind kind;
  final AppErrorSubtype subtype;
}
