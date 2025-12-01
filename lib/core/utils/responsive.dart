import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

/// Responsive utility class for handling different screen sizes and densities
class Responsive {
  static void init(BuildContext context) {
    ScreenUtil.init(
      context,
      designSize: const Size(375, 812), // iPhone X design size
      minTextAdapt: true,
      splitScreenMode: true,
    );
  }

  /// Get responsive width
  static double width(double width) => width.w;

  /// Get responsive height
  static double height(double height) => height.h;

  /// Get responsive font size (respects text scale factor)
  static double fontSize(double size) => size.sp;

  /// Get responsive radius
  static double radius(double radius) => radius.r;

  /// Get screen width
  static double screenWidth(BuildContext context) =>
      MediaQuery.of(context).size.width;

  /// Get screen height
  static double screenHeight(BuildContext context) =>
      MediaQuery.of(context).size.height;

  /// Check if device is tablet
  static bool isTablet(BuildContext context) {
    final width = screenWidth(context);
    return width >= 600;
  }

  /// Check if device is mobile
  static bool isMobile(BuildContext context) {
    final width = screenWidth(context);
    return width < 600;
  }

  /// Check if device is desktop
  static bool isDesktop(BuildContext context) {
    final width = screenWidth(context);
    return width >= 1200;
  }

  /// Get responsive padding
  static EdgeInsets padding({
    double? all,
    double? horizontal,
    double? vertical,
    double? top,
    double? bottom,
    double? left,
    double? right,
  }) {
    if (all != null) {
      return EdgeInsets.all(all.w);
    }
    return EdgeInsets.only(
      top: (top ?? vertical ?? 0).h,
      bottom: (bottom ?? vertical ?? 0).h,
      left: (left ?? horizontal ?? 0).w,
      right: (right ?? horizontal ?? 0).w,
    );
  }

  /// Get responsive margin
  static EdgeInsets margin({
    double? all,
    double? horizontal,
    double? vertical,
    double? top,
    double? bottom,
    double? left,
    double? right,
  }) {
    if (all != null) {
      return EdgeInsets.all(all.w);
    }
    return EdgeInsets.only(
      top: (top ?? vertical ?? 0).h,
      bottom: (bottom ?? vertical ?? 0).h,
      left: (left ?? horizontal ?? 0).w,
      right: (right ?? horizontal ?? 0).w,
    );
  }

  /// Get responsive spacing
  static SizedBox spacing({double? width, double? height}) {
    return SizedBox(width: width?.w, height: height?.h);
  }
}

/// Extension for responsive text scaling
extension ResponsiveText on TextStyle {
  TextStyle get responsive => copyWith(
    fontSize: fontSize != null ? Responsive.fontSize(fontSize!) : null,
  );
}
