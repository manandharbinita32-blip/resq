
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';

import 'users/screens/auth_wrapper.dart';
import 'admin/screens/animal_reporting_form.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp();

  runApp(const ResQApp());
}

class ResQApp extends StatelessWidget {
  const ResQApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'ResQ',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
      ),
      home: const AuthWrapper(),
      routes: {
        '/animal-report': (context) =>
        const AnimalReportingForm(),
      },
    );
  }
}
