import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'screens/splash_screen.dart';
import 'utils/constants.dart';

// Nilai diambil dari supabase.json lewat --dart-define-from-file
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: supabaseUrl,
    anonKey: supabaseAnonKey,
  );

  runApp(const SmartReportApp());
}

// Shortcut agar client Supabase bisa dipakai di semua halaman
final supabase = Supabase.instance.client;

class SmartReportApp extends StatelessWidget {
  const SmartReportApp({super.key});

  ThemeData _temaSoftPink() {
    final scheme = ColorScheme.fromSeed(seedColor: pinkUtama).copyWith(
      primary: pinkUtama,
      onPrimary: Colors.white,
      primaryContainer: pinkPucat,
      onPrimaryContainer: const Color(0xFF8C2F55),
      secondary: const Color(0xFFF4A6C1),
      surface: Colors.white,
    );

    final radius14 = BorderRadius.circular(14);

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: latarPink,
      textTheme: GoogleFonts.poppinsTextTheme(),
      appBarTheme: AppBarTheme(
        backgroundColor: latarPink,
        foregroundColor: teksGelap,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: GoogleFonts.poppins(
          fontSize: 18,
          fontWeight: FontWeight.w600,
          color: teksGelap,
        ),
      ),
      cardTheme: CardThemeData(
        color: Colors.white,
        elevation: 2,
        shadowColor: pinkUtama.withValues(alpha: 0.18),
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        prefixIconColor: pinkUtama,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
        border: OutlineInputBorder(
          borderRadius: radius14,
          borderSide: const BorderSide(color: pinkMuda),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: radius14,
          borderSide: const BorderSide(color: pinkMuda),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: radius14,
          borderSide: const BorderSide(color: pinkUtama, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: radius14,
          borderSide: const BorderSide(color: Colors.redAccent),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: radius14,
          borderSide: const BorderSide(color: Colors.redAccent, width: 2),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: pinkUtama,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(borderRadius: radius14),
          textStyle: GoogleFonts.poppins(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: radius14),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: pinkUtama,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: Colors.white,
        selectedItemColor: pinkUtama,
        unselectedItemColor: Color(0xFFB59AA6),
        type: BottomNavigationBarType.fixed,
        elevation: 12,
        showUnselectedLabels: true,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: teksGelap,
        shape: RoundedRectangleBorder(borderRadius: radius14),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartReport',
      debugShowCheckedModeBanner: false,
      theme: _temaSoftPink(),
      home: const SplashScreen(),
    );
  }
}