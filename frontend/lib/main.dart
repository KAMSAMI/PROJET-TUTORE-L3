import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import 'package:firebase_core/firebase_core.dart';
import 'providers/facility_provider.dart';
import 'providers/first_aid_provider.dart';
import 'providers/feedback_provider.dart';
import 'providers/stats_provider.dart';
import 'providers/alert_provider.dart';
import 'screens/splash_screen.dart';
import 'services/hive_service.dart';
import 'services/api_service.dart';

String userId = const Uuid().v4();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  await HiveService().init();
  runApp(const MedicalEmergencyApp());
}

class MedicalEmergencyApp extends StatelessWidget {
  const MedicalEmergencyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final apiService = ApiService(userId: userId);
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FacilityProvider(apiService: apiService)),
        ChangeNotifierProvider(create: (_) => FirstAidProvider(apiService: apiService)),
        ChangeNotifierProvider(create: (_) => FeedbackProvider(apiService: apiService)),
        ChangeNotifierProvider(create: (_) => StatsProvider()),
        ChangeNotifierProvider(create: (_) => AlertProvider(apiService: apiService)),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'Urgences Médicales',
        theme: ThemeData(
          primarySwatch: Colors.red,
          textTheme: const TextTheme(
            bodyMedium: TextStyle(fontSize: 18),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(100, 50),
              textStyle: const TextStyle(fontSize: 18),
            ),
          ),
        ),
        home: const SplashScreen(),
      ),
    );
  }
}