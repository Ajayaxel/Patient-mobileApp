import 'package:flutter/material.dart';

class AppLayout {
  /// Global standard horizontal padding for the screen body
  static const double horizontalPadding = 18.0;
  
  /// Global standard vertical padding for the screen body
  static const double verticalPadding = 16.0;
  
  /// Standard EdgeInsets padding for screens
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: horizontalPadding,
    vertical: verticalPadding,
  );

  /// Get responsive horizontal padding based on screen width
  static double getResponsiveHorizontalPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    if (width < 360) {
      return 14.0; // Narrow screens (e.g. iPhone SE, Nexus 4)
    } else if (width > 600) {
      return 24.0; // Wide screens or tablets
    }
    return horizontalPadding;
  }

  /// Get responsive screen padding (EdgeInsets) adapting to both narrow and short devices
  static EdgeInsets getResponsiveScreenPadding(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final height = MediaQuery.of(context).size.height;
    
    double hPadding = horizontalPadding;
    double vPadding = verticalPadding;

    if (width < 360) {
      hPadding = 14.0;
    }
    if (height < 680) {
      vPadding = 12.0; // Tighter vertical padding for short screens
    }

    return EdgeInsets.symmetric(horizontal: hPadding, vertical: vPadding);
  }

  /// Scale spacing down for smaller phones dynamically
  static double getResponsiveSpacing(BuildContext context, double baseSpacing) {
    final height = MediaQuery.of(context).size.height;
    if (height < 680) {
      return baseSpacing * 0.65; // Scale down spacing by 35% on shorter screens
    }
    return baseSpacing;
  }
}
