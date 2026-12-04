abstract final class DosebellSpacing {
  static const double x1 = 4;
  static const double x2 = 8;
  static const double x3 = 12;
  static const double x4 = 16;
  static const double x6 = 24;
  static const double x8 = 32;
}

abstract final class DosebellSizing {
  static const double touchTarget = 48;
  static const double takenButtonHeight = 56;
  static const double cardRadius = 16;
  static const double inputRadius = 12;
}

abstract final class DosebellMotion {
  static const Duration tap = Duration(milliseconds: 120);
  static const Duration layout = Duration(milliseconds: 200);
  static const Duration sheet = Duration(milliseconds: 250);
}
