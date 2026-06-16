import 'package:flutter/material.dart';

extension ContextThemeX on BuildContext {
  /// Provides quick access to the current theme instance.
  ThemeData get theme => Theme.of(this);

  /// Provides quick access to the current color scheme.
  ColorScheme get colors => Theme.of(this).colorScheme;

  /// Provides quick access to the current text theme.
  TextTheme get texts => Theme.of(this).textTheme;
}
