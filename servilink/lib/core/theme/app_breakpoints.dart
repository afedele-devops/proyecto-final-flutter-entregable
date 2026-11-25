import 'package:flutter_screenutil_plus/flutter_screenutil_plus.dart';

/// Shared screen-width breakpoints for adaptive ServiLink layouts.
abstract final class AppBreakpoints {
  static const double mobileMaxWidth = 600;
  static const double tabletMaxWidth = 1024;
  static const double desktopMaxWidth = 1366;

  // The package selects a breakpoint when width >= its value. The small
  // fraction keeps the table's upper bounds inclusive (<= 600, <= 1024...).
  static const Breakpoints screen = Breakpoints(
    xs: 0,
    sm: mobileMaxWidth + 0.001,
    md: tabletMaxWidth + 0.001,
    lg: desktopMaxWidth + 0.001,
    xl: 1600,
    xxl: 1920,
  );
}
