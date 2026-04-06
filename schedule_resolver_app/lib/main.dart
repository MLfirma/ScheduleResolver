
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import 'providers/schedule_provider.dart';
import 'services/ai_schedule_services.dart';
import 'screens/dashboard_screen.dart';

void main() {
  runApp(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (_) => ScheduleProviders()),
          ChangeNotifierProvider(create: (_) => AiScheduleService())
        ],
        child: const ScheduleResolverApp(),
      )
  );
}

class ScheduleResolverApp extends StatelessWidget {
  const ScheduleResolverApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'RESOLVER OF SCHEDULE',
      theme: ThemeData(
          colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      useMaterial3: true,
      textTheme: GoogleFonts.interTextTheme(Theme.of(context).textTheme),
    ),
    home: const DashboardScreen(),
    );
    }
}
