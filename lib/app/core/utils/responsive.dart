import 'package:flutter/material.dart';

abstract class Responsive {
  /// Returns true when the current layout is mobile sized.
  static bool isMobile(BuildContext context) {
    return MediaQuery.of(context).size.width < 600;
  }

  /// Returns true when the current layout is tablet sized.
  static bool isTablet(BuildContext context) {
    final double width = MediaQuery.of(context).size.width;
    return width >= 600 && width < 1024;
  }

  /// Returns true when the current layout is desktop sized.
  static bool isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1024;
  }
}
