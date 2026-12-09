// Converts domain colors to Flutter colors for the lighting widgets.

import 'package:material_ui/material_ui.dart';

import '../domain/rgb.dart';

Color toColor(Rgb c) => Color.fromARGB(255, c.r, c.g, c.b);
