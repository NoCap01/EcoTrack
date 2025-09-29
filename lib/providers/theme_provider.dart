import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';
import 'package:flutter/material.dart';

class ThemeProvider with ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.system;
  bool _isSystemDark = false;
  late ThemeData _lightTheme;
  late ThemeData _darkTheme;
  SharedPreferences? _prefs;

  // Getters
  ThemeMode get themeMode => _themeMode;
  bool get isDarkMode =>
      _themeMode == ThemeMode.dark ||
      (_themeMode == ThemeMode.system && _isSystemDark);
  ThemeData get currentTheme => isDarkMode ? _darkTheme : _lightTheme;
  ThemeData get lightTheme => _lightTheme;
  ThemeData get darkTheme => _darkTheme;
  bool get isSystemMode => _themeMode == ThemeMode.system;

  // Constructor with lazy initialization
  ThemeProvider() {
    _initThemes();
    _loadThemePreference();
    _detectSystemTheme();
  }

  // Detect system theme changes
  void _detectSystemTheme() {
    final brightness =
        SchedulerBinding.instance.platformDispatcher.platformBrightness;
    _isSystemDark = brightness == Brightness.dark;

    // Listen for system theme changes
    SchedulerBinding.instance.platformDispatcher.onPlatformBrightnessChanged =
        () {
      final newBrightness =
          SchedulerBinding.instance.platformDispatcher.platformBrightness;
      if (_isSystemDark != (newBrightness == Brightness.dark)) {
        _isSystemDark = newBrightness == Brightness.dark;
        if (_themeMode == ThemeMode.system) {
          _updateSystemUI();
          notifyListeners();
        }
      }
    };
  }

  // Initialize themes with comprehensive styling
  void _initThemes() {
    final baseTextTheme = GoogleFonts.interTextTheme();

    // Enhanced light theme
    _lightTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: const ColorScheme.light(
        primary: AppConstants.lightPrimary,
        onPrimary: Colors.white,
        secondary: AppConstants.lightSecondary,
        onSecondary: Colors.white,
        tertiary: AppConstants.lightTertiary,
        surface: AppConstants.lightSurface,
        onSurface: AppConstants.lightText,
        error: AppConstants.errorColor,
        onError: Colors.white,
        outline: AppConstants.lightBorder,
        surfaceContainerHighest: AppConstants.lightCard,
        onSurfaceVariant: AppConstants.lightTextSecondary,
      ),
      scaffoldBackgroundColor: AppConstants.lightBackground,
      textTheme: baseTextTheme.apply(
        bodyColor: AppConstants.lightText,
        displayColor: AppConstants.lightText,
      ),
      fontFamily: GoogleFonts.inter().fontFamily,

      // AppBar Theme
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 2,
        backgroundColor: AppConstants.lightPrimary,
        foregroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: Colors.white,
          letterSpacing: 0.5,
        ),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),

      // Card Theme
      cardTheme: CardThemeData(
        elevation: 2,
        shadowColor: AppConstants.lightShadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        ),
        color: AppConstants.lightCard,
        surfaceTintColor: Colors.transparent,
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppConstants.lightSurface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          borderSide: const BorderSide(color: AppConstants.lightBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          borderSide: const BorderSide(color: AppConstants.lightBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          borderSide:
              const BorderSide(color: AppConstants.lightPrimary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          borderSide:
              const BorderSide(color: AppConstants.errorColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingMedium,
          vertical: AppConstants.paddingMedium,
        ),
        labelStyle: const TextStyle(color: AppConstants.lightTextSecondary),
        hintStyle:
            TextStyle(color: AppConstants.lightTextSecondary.withOpacity(0.7)),
      ),

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.lightPrimary,
          foregroundColor: Colors.white,
          elevation: 2,
          shadowColor: AppConstants.lightPrimary.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingLarge,
            vertical: AppConstants.paddingMedium,
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),

      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppConstants.lightPrimary,
          side: const BorderSide(color: AppConstants.lightPrimary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingLarge,
            vertical: AppConstants.paddingMedium,
          ),
        ),
      ),

      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppConstants.lightPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          ),
        ),
      ),

      // Bottom Navigation Bar Theme
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppConstants.lightSurface,
        selectedItemColor: AppConstants.lightPrimary,
        unselectedItemColor: AppConstants.lightTextSecondary,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600),
      ),

      // Tab Bar Theme
      tabBarTheme: const TabBarThemeData(
        labelColor: Colors.white,
        unselectedLabelColor: Colors.white70,
        indicatorColor: Colors.white,
        labelStyle: TextStyle(fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.normal),
      ),

      // Divider Theme
      dividerTheme: DividerThemeData(
        color: AppConstants.lightBorder.withOpacity(0.5),
        thickness: 1,
        space: 1,
      ),

      // Switch Theme
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppConstants.lightPrimary;
          }
          return Colors.grey.shade400;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppConstants.lightPrimary.withOpacity(0.5);
          }
          return Colors.grey.shade300;
        }),
      ),

      visualDensity: VisualDensity.adaptivePlatformDensity,
    );

    // Enhanced dark theme
    _darkTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: const ColorScheme.dark(
        primary: AppConstants.darkPrimary,
        onPrimary: AppConstants.darkSurface,
        secondary: AppConstants.darkSecondary,
        onSecondary: AppConstants.darkText,
        tertiary: AppConstants.darkTertiary,
        surface: AppConstants.darkSurface,
        onSurface: AppConstants.darkText,
        error: AppConstants.errorColor,
        onError: AppConstants.darkText,
        outline: AppConstants.darkBorder,
        surfaceContainerHighest: AppConstants.darkCard,
        onSurfaceVariant: AppConstants.darkTextSecondary,
      ),
      scaffoldBackgroundColor: AppConstants.darkBackground,
      textTheme: baseTextTheme.apply(
        bodyColor: AppConstants.darkText,
        displayColor: AppConstants.darkText,
      ),
      fontFamily: GoogleFonts.inter().fontFamily,

      // AppBar Theme
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
        scrolledUnderElevation: 2,
        backgroundColor: AppConstants.darkSurface,
        foregroundColor: AppConstants.darkText,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w600,
          color: AppConstants.darkText,
          letterSpacing: 0.5,
        ),
        systemOverlayStyle: SystemUiOverlayStyle.light,
      ),

      // Card Theme
      cardTheme: CardThemeData(
        elevation: 4,
        shadowColor: AppConstants.darkShadow,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusLarge),
        ),
        color: AppConstants.darkCard,
        surfaceTintColor: Colors.transparent,
      ),

      // Input Decoration Theme
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: AppConstants.darkCard,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          borderSide: const BorderSide(color: AppConstants.darkBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          borderSide: const BorderSide(color: AppConstants.darkBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          borderSide:
              const BorderSide(color: AppConstants.darkPrimary, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          borderSide:
              const BorderSide(color: AppConstants.errorColor, width: 2),
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.paddingMedium,
          vertical: AppConstants.paddingMedium,
        ),
        labelStyle: const TextStyle(color: AppConstants.darkTextSecondary),
        hintStyle:
            TextStyle(color: AppConstants.darkTextSecondary.withOpacity(0.7)),
      ),

      // Elevated Button Theme
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppConstants.darkPrimary,
          foregroundColor: AppConstants.darkSurface,
          elevation: 4,
          shadowColor: AppConstants.darkPrimary.withOpacity(0.3),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingLarge,
            vertical: AppConstants.paddingMedium,
          ),
          textStyle: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.5,
          ),
        ),
      ),

      // Outlined Button Theme
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppConstants.darkPrimary,
          side: const BorderSide(color: AppConstants.darkPrimary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          ),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.paddingLarge,
            vertical: AppConstants.paddingMedium,
          ),
        ),
      ),

      // Text Button Theme
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppConstants.darkPrimary,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusMedium),
          ),
        ),
      ),

      // Bottom Navigation Bar Theme
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: AppConstants.darkSurface,
        selectedItemColor: AppConstants.darkPrimary,
        unselectedItemColor: AppConstants.darkTextSecondary,
        elevation: 8,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: TextStyle(fontWeight: FontWeight.w600),
      ),

      // Tab Bar Theme
      tabBarTheme: const TabBarThemeData(
        labelColor: AppConstants.darkText,
        unselectedLabelColor: AppConstants.darkTextSecondary,
        indicatorColor: AppConstants.darkPrimary,
        labelStyle: TextStyle(fontWeight: FontWeight.w600),
        unselectedLabelStyle: TextStyle(fontWeight: FontWeight.normal),
      ),

      // Divider Theme
      dividerTheme: DividerThemeData(
        color: AppConstants.darkBorder.withOpacity(0.5),
        thickness: 1,
        space: 1,
      ),

      // Switch Theme
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppConstants.darkPrimary;
          }
          return AppConstants.darkTextSecondary;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) {
            return AppConstants.darkPrimary.withOpacity(0.5);
          }
          return AppConstants.darkBorder;
        }),
      ),

      visualDensity: VisualDensity.adaptivePlatformDensity,
    );
  }

  // Load theme preference with caching
  Future<void> _loadThemePreference() async {
    try {
      _prefs ??= await SharedPreferences.getInstance();
      final themeModeString = _prefs?.getString('themeMode') ?? 'system';
      _themeMode = ThemeMode.values.firstWhere(
        (mode) => mode.toString().split('.').last == themeModeString,
        orElse: () => ThemeMode.system,
      );
      _updateSystemUI();
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading theme preference: $e');
    }
  }

  // Update system UI overlay style
  void _updateSystemUI() {
    final isCurrentlyDark = isDarkMode;
    SystemChrome.setSystemUIOverlayStyle(SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness:
          isCurrentlyDark ? Brightness.light : Brightness.dark,
      statusBarBrightness: isCurrentlyDark ? Brightness.dark : Brightness.light,
      systemNavigationBarColor: isCurrentlyDark
          ? AppConstants.darkSurface
          : AppConstants.lightSurface,
      systemNavigationBarIconBrightness:
          isCurrentlyDark ? Brightness.light : Brightness.dark,
    ));
  }

  // Set theme mode with optimized storage
  Future<void> setThemeMode(ThemeMode mode) async {
    if (_themeMode == mode) return;

    _themeMode = mode;
    _updateSystemUI();
    notifyListeners();

    try {
      await _prefs?.setString('themeMode', mode.toString().split('.').last);
    } catch (e) {
      debugPrint('Error saving theme preference: $e');
    }
  }

  // Toggle theme (cycles through system -> light -> dark -> system)
  Future<void> toggleTheme() async {
    switch (_themeMode) {
      case ThemeMode.system:
        await setThemeMode(ThemeMode.light);
        break;
      case ThemeMode.light:
        await setThemeMode(ThemeMode.dark);
        break;
      case ThemeMode.dark:
        await setThemeMode(ThemeMode.system);
        break;
    }
  }

  // Quick setters for specific themes
  Future<void> setLightTheme() => setThemeMode(ThemeMode.light);
  Future<void> setDarkTheme() => setThemeMode(ThemeMode.dark);
  Future<void> setSystemTheme() => setThemeMode(ThemeMode.system);

  // Get theme mode display name
  String get themeModeDisplayName {
    switch (_themeMode) {
      case ThemeMode.system:
        return 'System';
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
    }
  }

  // Get theme mode icon
  IconData get themeModeIcon {
    switch (_themeMode) {
      case ThemeMode.system:
        return Icons.brightness_auto_rounded;
      case ThemeMode.light:
        return Icons.light_mode_rounded;
      case ThemeMode.dark:
        return Icons.dark_mode_rounded;
    }
  }

  // Method to dispose of resources
  @override
  void dispose() {
    _prefs = null;
    super.dispose();
  }
}
