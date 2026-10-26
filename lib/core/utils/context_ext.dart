import 'package:flutter/material.dart';

import '../../app/theme/app_colors.dart';

extension BuildContextX on BuildContext {
  ThemeData get theme => Theme.of(this);
  TextTheme get text => Theme.of(this).textTheme;
  NovaColors get colors => Theme.of(this).extension<NovaColors>()!;
  bool get isDark => Theme.of(this).brightness == Brightness.dark;
  Size get screenSize => MediaQuery.sizeOf(this);
  double get bottomInset => MediaQuery.viewInsetsOf(this).bottom;
}
