import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'models/clinic_repository.dart';
import 'screens/student_visit_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final repository = ClinicRepository();
  await repository.initialize();

  runApp(ClinicVisitApp(repository: repository));
}

class ClinicVisitApp extends StatelessWidget {
  const ClinicVisitApp({super.key, required this.repository});

  final ClinicRepository repository;

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(seedColor: const Color(0xFF2E6B5C));
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    final body = GoogleFonts.nunitoTextTheme(base.textTheme);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Campus Clinic',
      theme: base.copyWith(
        scaffoldBackgroundColor: const Color(0xFFF4F8F6),
        textTheme: body.copyWith(
          headlineLarge: GoogleFonts.outfit(textStyle: body.headlineLarge),
          headlineMedium: GoogleFonts.outfit(textStyle: body.headlineMedium),
          headlineSmall: GoogleFonts.outfit(textStyle: body.headlineSmall),
          titleLarge: GoogleFonts.outfit(textStyle: body.titleLarge),
          titleMedium: GoogleFonts.outfit(textStyle: body.titleMedium),
        ),
        appBarTheme: AppBarTheme(
          backgroundColor: scheme.primary,
          foregroundColor: scheme.onPrimary,
          elevation: 0,
          titleTextStyle: GoogleFonts.outfit(
            fontSize: 20,
            fontWeight: FontWeight.w600,
            color: scheme.onPrimary,
          ),
        ),
      ),
      home: StudentVisitScreen(repository: repository),
    );
  }
}