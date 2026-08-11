/// 8px-grid spacing scale, used instead of ad-hoc EdgeInsets values so every
/// screen shares the same rhythm.
class AppSpacing {
  AppSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
}

/// Corner radii. Everything tappable or card-shaped uses one of these —
/// large, soft, rounded — rather than sharp Material-default corners.
class AppRadius {
  AppRadius._();

  static const double sm = 12;
  static const double md = 16;
  static const double lg = 20;
  static const double xl = 28;
  static const double pill = 999;
}

/// Standard micro-interaction durations/curves shared by every animated
/// primitive (buttons, cards, page transitions) so motion feels like one
/// system instead of per-widget one-offs.
class AppMotion {
  AppMotion._();

  static const Duration fast = Duration(milliseconds: 120);
  static const Duration standard = Duration(milliseconds: 220);
  static const Duration slow = Duration(milliseconds: 320);
}
