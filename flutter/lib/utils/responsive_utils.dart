import 'package:flutter/widgets.dart';

enum ScreenType {
  mobile,
  tablet,
  desktop,
}

class ResponsiveUtils {
  static ScreenType getScreenType(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 600) {
      return ScreenType.mobile;
    } else if (width < 1200) {
      return ScreenType.tablet;
    } else {
      return ScreenType.desktop;
    }
  }

  static bool isMobile(BuildContext context) => getScreenType(context) == ScreenType.mobile;

  static bool isTablet(BuildContext context) => getScreenType(context) == ScreenType.tablet;

  static bool isDesktop(BuildContext context) => getScreenType(context) == ScreenType.desktop;

  static double getPadding(BuildContext context) {
    switch (getScreenType(context)) {
      case ScreenType.mobile:
        return 16;
      case ScreenType.tablet:
        return 24;
      case ScreenType.desktop:
        return 32;
    }
  }

  static double getCardPadding(BuildContext context) {
    switch (getScreenType(context)) {
      case ScreenType.mobile:
        return 16;
      case ScreenType.tablet:
        return 20;
      case ScreenType.desktop:
        return 24;
    }
  }

  static double getSpacing(BuildContext context) {
    switch (getScreenType(context)) {
      case ScreenType.mobile:
        return 12;
      case ScreenType.tablet:
        return 16;
      case ScreenType.desktop:
        return 20;
    }
  }

  static double getIconSize(BuildContext context) {
    switch (getScreenType(context)) {
      case ScreenType.mobile:
        return 24;
      case ScreenType.tablet:
        return 28;
      case ScreenType.desktop:
        return 32;
    }
  }

  static double getTitleSize(BuildContext context) {
    switch (getScreenType(context)) {
      case ScreenType.mobile:
        return 18;
      case ScreenType.tablet:
        return 22;
      case ScreenType.desktop:
        return 26;
    }
  }

  static double getBodySize(BuildContext context) {
    switch (getScreenType(context)) {
      case ScreenType.mobile:
        return 14;
      case ScreenType.tablet:
        return 16;
      case ScreenType.desktop:
        return 18;
    }
  }

  static int getGridCrossAxisCount(BuildContext context) {
    switch (getScreenType(context)) {
      case ScreenType.mobile:
        return 3;
      case ScreenType.tablet:
        return 4;
      case ScreenType.desktop:
        return 6;
    }
  }

  static double getGridChildAspectRatio(BuildContext context) {
    switch (getScreenType(context)) {
      case ScreenType.mobile:
        return 0.9;
      case ScreenType.tablet:
        return 0.95;
      case ScreenType.desktop:
        return 1.0;
    }
  }

  static double getGridSpacing(BuildContext context) {
    switch (getScreenType(context)) {
      case ScreenType.mobile:
        return 12;
      case ScreenType.tablet:
        return 16;
      case ScreenType.desktop:
        return 20;
    }
  }

  static double getMaxWidth(BuildContext context) {
    switch (getScreenType(context)) {
      case ScreenType.mobile:
        return double.infinity;
      case ScreenType.tablet:
        return 720;
      case ScreenType.desktop:
        return 1200;
    }
  }

  static Widget responsivePadding({
    required BuildContext context,
    required Widget child,
    EdgeInsets? customPadding,
  }) {
    return Padding(
      padding: customPadding ?? EdgeInsets.all(getPadding(context)),
      child: child,
    );
  }

  static Widget responsiveContainer({
    required BuildContext context,
    required Widget child,
    double? width,
    double? height,
    Decoration? decoration,
  }) {
    return Center(
      child: Container(
        width: width ?? getMaxWidth(context),
        height: height,
        decoration: decoration,
        child: child,
      ),
    );
  }

  static Widget adaptiveLayout({
    required BuildContext context,
    required Widget mobile,
    required Widget tablet,
    required Widget desktop,
  }) {
    switch (getScreenType(context)) {
      case ScreenType.mobile:
        return mobile;
      case ScreenType.tablet:
        return tablet;
      case ScreenType.desktop:
        return desktop;
    }
  }
}

extension ResponsiveContext on BuildContext {
  ScreenType get screenType => ResponsiveUtils.getScreenType(this);
  bool get isMobile => ResponsiveUtils.isMobile(this);
  bool get isTablet => ResponsiveUtils.isTablet(this);
  bool get isDesktop => ResponsiveUtils.isDesktop(this);
  double get responsivePadding => ResponsiveUtils.getPadding(this);
  double get responsiveSpacing => ResponsiveUtils.getSpacing(this);
  double get responsiveIconSize => ResponsiveUtils.getIconSize(this);
  double get responsiveTitleSize => ResponsiveUtils.getTitleSize(this);
  double get responsiveBodySize => ResponsiveUtils.getBodySize(this);
}
