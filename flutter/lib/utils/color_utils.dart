import 'package:flutter/material.dart';

class ColorUtils {
  static Color withAlpha(Color color, double alpha) {
    return color.withValues(alpha: alpha);
  }
}