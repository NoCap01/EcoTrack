import 'package:flutter/material.dart';

class AppConstants {
  // App info
  static const String appName = 'EcoTrack';
  static const String appVersion = '1.0.0';

  // Routes
  static const String loginRoute = '/login';
  static const String registerRoute = '/register';
  static const String homeRoute = '/home';
  static const String dashboardRoute = '/dashboard';
  static const String addEntryRoute = '/add_entry';
  static const String historyRoute = '/history';
  static const String profileRoute = '/profile';

  // 🎨 LIGHT THEME COLORS
  static const Color lightPrimary = Color(0xFF238636);
  static const Color lightSecondary = Color(0xFF2EA043);
  static const Color lightTertiary = Color(0xFF1A7F37);
  static const Color lightBackground = Color(0xFFF6F8FA);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightCard = Color(0xFFFFFFFF);
  static const Color lightText = Color(0xFF24292F);
  static const Color lightTextSecondary = Color(0xFF656D76);
  static const Color lightBorder = Color(0xFFD0D7DE);

  // 🌙 DARK THEME COLORS
  static const Color darkPrimary = Color(0xFF2EA043);
  static const Color darkSecondary = Color(0xFF238636);
  static const Color darkTertiary = Color(0xFF3FB950);
  static const Color darkBackground = Color(0xFF010409);
  static const Color darkSurface = Color(0xFF0D1117);
  static const Color darkCard = Color(0xFF161B22);
  static const Color darkText = Color(0xFFF0F6FC);
  static const Color darkTextSecondary = Color(0xFF8B949E);
  static const Color darkBorder = Color(0xFF30363D);

  // 🎯 SEMANTIC COLORS (Work in both themes)
  static const Color errorColor = Color(0xFFFF6B6B);
  static const Color warningColor = Color(0xFFFFB74D);
  static const Color successColor = Color(0xFF2EA043);
  static const Color infoColor = Color(0xFF3B82F6);

  // 🌈 CATEGORY COLORS (Enhanced for dark mode)
  static const Map<String, Color> categoryColors = {
    'travel': Color(0xFF3B82F6), // Blue
    'food': Color(0xFF10B981), // Emerald
    'electricity': Color(0xFFF59E0B), // Amber
    'shopping': Color(0xFF8B5CF6), // Violet
    'home': Color(0xFFEF4444), // Red
    'waste': Color(0xFFEC4899), // Pink
    'digital': Color(0xFF6366F1), // Indigo
  };

  // 🌈 CATEGORY COLORS DARK (For dark theme)
  static const Map<String, Color> categoryColorsDark = {
    'travel': Color(0xFF60A5FA), // Light Blue
    'food': Color(0xFF34D399), // Light Emerald
    'electricity': Color(0xFFFBBF24), // Light Amber
    'shopping': Color(0xFFA78BFA), // Light Violet
    'home': Color(0xFFF87171), // Light Red
    'waste': Color(0xFFF472B6), // Light Pink
    'digital': Color(0xFF818CF8), // Light Indigo
  };

  // 📊 GRADIENT COLORS
  static const List<Color> primaryGradient = [
    Color(0xFF238636),
    Color(0xFF2EA043),
  ];

  static const List<Color> primaryGradientDark = [
    Color(0xFF2EA043),
    Color(0xFF3FB950),
  ];

  static const List<Color> cardGradientLight = [
    Color(0xFFFFFFFF),
    Color(0xFFF8FAFC),
  ];

  static const List<Color> cardGradientDark = [
    Color(0xFF161B22),
    Color(0xFF21262D),
  ];

  // ✨ SHADOW COLORS
  static const Color lightShadow = Color(0x0F000000);
  static const Color darkShadow = Color(0x40000000);

  // 🎨 TEXT STYLES (Theme-aware)
  static const TextStyle headingStyle = TextStyle(
    fontSize: 28,
    fontWeight: FontWeight.bold,
    letterSpacing: -0.5,
    height: 1.2,
  );

  static const TextStyle subheadingStyle = TextStyle(
    fontSize: 22,
    fontWeight: FontWeight.w600,
    letterSpacing: -0.2,
    height: 1.3,
  );

  static const TextStyle titleStyle = TextStyle(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    letterSpacing: 0,
    height: 1.3,
  );

  static const TextStyle bodyLargeStyle = TextStyle(
    fontSize: 18,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.4,
  );

  static const TextStyle bodyStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    letterSpacing: 0,
    height: 1.5,
  );

  static const TextStyle bodySmallStyle = TextStyle(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    letterSpacing: 0.1,
    height: 1.4,
  );

  static const TextStyle captionStyle = TextStyle(
    fontSize: 12,
    fontWeight: FontWeight.w500,
    letterSpacing: 0.3,
    height: 1.3,
  );

  static const TextStyle buttonStyle = TextStyle(
    fontSize: 16,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.5,
  );

  // 📏 SPACING & DIMENSIONS
  static const double paddingXSmall = 4.0;
  static const double paddingSmall = 8.0;
  static const double paddingMedium = 16.0;
  static const double paddingLarge = 24.0;
  static const double paddingXLarge = 32.0;
  static const double paddingXXLarge = 48.0;

  // 🔄 BORDER RADIUS
  static const double radiusXSmall = 4.0;
  static const double radiusSmall = 8.0;
  static const double radiusMedium = 12.0;
  static const double radiusLarge = 16.0;
  static const double radiusXLarge = 20.0;
  static const double radiusXXLarge = 24.0;
  static const double radiusRound = 100.0;

  // ⏱️ ANIMATION DURATIONS
  static const Duration shortAnimationDuration = Duration(milliseconds: 150);
  static const Duration mediumAnimationDuration = Duration(milliseconds: 300);
  static const Duration longAnimationDuration = Duration(milliseconds: 500);
  static const Duration extraLongAnimationDuration =
      Duration(milliseconds: 800);

  // 📱 RESPONSIVE BREAKPOINTS
  static const double mobileBreakpoint = 600.0;
  static const double tabletBreakpoint = 1024.0;
  static const double desktopBreakpoint = 1440.0;

  // 🎯 COMPONENT DIMENSIONS
  static const double buttonHeight = 54.0;
  static const double buttonHeightSmall = 44.0;
  static const double inputHeight = 56.0;
  static const double cardElevation = 2.0;
  static const double cardElevationHover = 8.0;
  static const double appBarHeight = 64.0;
  static const double bottomNavHeight = 80.0;

  // 👤 DEFAULT AVATAR
  static const String defaultAvatarUrl =
      'https://www.gravatar.com/avatar/00000000000000000000000000000000?d=mp&f=y';

  // 🔥 CATEGORY ICONS (Enhanced)
  static const Map<String, IconData> categoryIcons = {
    'travel': Icons.directions_car_rounded,
    'food': Icons.restaurant_rounded,
    'electricity': Icons.bolt_rounded,
    'shopping': Icons.shopping_bag_rounded,
    'home': Icons.home_rounded,
    'waste': Icons.delete_rounded,
    'digital': Icons.play_circle_rounded,
  };

  // 🎨 HELPER METHODS FOR THEME-AWARE COLORS
  static Color getPrimaryColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkPrimary
        : lightPrimary;
  }

  static Color getBackgroundColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkBackground
        : lightBackground;
  }

  static Color getSurfaceColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkSurface
        : lightSurface;
  }

  static Color getCardColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkCard
        : lightCard;
  }

  static Color getTextColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkText
        : lightText;
  }

  static Color getTextSecondaryColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkTextSecondary
        : lightTextSecondary;
  }

  static Color getBorderColor(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? darkBorder
        : lightBorder;
  }

  static Color getCategoryColor(String category, BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final colorMap = isDark ? categoryColorsDark : categoryColors;
    return colorMap[category] ?? (isDark ? darkPrimary : lightPrimary);
  }

  static List<Color> getPrimaryGradient(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? primaryGradientDark
        : primaryGradient;
  }

  static List<Color> getCardGradient(BuildContext context) {
    return Theme.of(context).brightness == Brightness.dark
        ? cardGradientDark
        : cardGradientLight;
  }

  // 🌟 BEAUTIFUL SHADOWS
  static List<BoxShadow> getCardShadow(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark ? darkShadow : lightShadow,
        blurRadius: isDark ? 8 : 4,
        offset: Offset(0, isDark ? 4 : 2),
        spreadRadius: 0,
      ),
    ];
  }

  static List<BoxShadow> getElevatedShadow(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return [
      BoxShadow(
        color: isDark ? darkShadow : lightShadow,
        blurRadius: isDark ? 16 : 8,
        offset: Offset(0, isDark ? 8 : 4),
        spreadRadius: 0,
      ),
    ];
  }

  // 🎭 THEME DECORATIONS
  static BoxDecoration getCardDecoration(BuildContext context) {
    return BoxDecoration(
      gradient: LinearGradient(
        colors: getCardGradient(context),
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(radiusLarge),
      border: Border.all(
        color: getBorderColor(context),
        width: 1,
      ),
      boxShadow: getCardShadow(context),
    );
  }

  static BoxDecoration getPrimaryGradientDecoration(BuildContext context) {
    return BoxDecoration(
      gradient: LinearGradient(
        colors: getPrimaryGradient(context),
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(radiusLarge),
      boxShadow: [
        BoxShadow(
          color: getPrimaryColor(context).withOpacity(0.3),
          blurRadius: 8,
          offset: const Offset(0, 4),
        ),
      ],
    );
  }

  // 💫 EMISSION CALCULATION CONSTANTS
  static const Map<String, double> emissionFactors = {
    'car_per_km': 0.21,
    'bus_per_km': 0.089,
    'train_per_km': 0.041,
    'plane_per_km': 0.255,
    'electricity_per_kwh': 0.92,
    'beef_per_kg': 60.0,
    'chicken_per_kg': 6.9,
    'vegan_meal': 1.5,
  };
}
