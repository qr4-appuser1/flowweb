import 'package:flowweb/screens/dynamic_screen.dart';
import 'package:flowweb/screens/dynamic_screen_two.dart';
import 'package:flowweb/screens/lambda_worker_creation.dart';
import 'package:flowweb/screens/workflow/po_screen.dart';
import 'package:flowweb/screens/workflow/po_second_screen.dart';
import 'package:flowweb/screens/workflow/po_third_screen.dart';
import 'package:flutter/material.dart';

import 'core/colors.dart';
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);

void main() {
  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (_, ThemeMode currentMode, __) {
        return MaterialApp(
          title: 'ERP',
          debugShowCheckedModeBanner: false,
          theme: lightTheme,
          darkTheme: darkTheme,
          themeMode: currentMode, // Listens for dark/light changes
          //home: const DynamicLambdaFlowScreen(),
          //home: const DynamicPayloadApp(),
         // home: const WorkflowApp(),
          home: const DynamicWorkflowApp1(),
        );
      },
    );
  }
  }



// Custom Color Constants


// Light Theme
final ThemeData lightTheme = ThemeData(
  brightness: Brightness.light,
  scaffoldBackgroundColor: Colors.grey[100],
  colorScheme: const ColorScheme.light(
    primary: slateGray,
    secondary: roseAccent,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: slateGray,
    foregroundColor: Colors.white,
  ),
);

// Dark Theme
final ThemeData darkTheme = ThemeData(
  brightness: Brightness.dark,
  scaffoldBackgroundColor: const Color(0xFF121212),
  colorScheme: const ColorScheme.dark(
    primary: slateGray,
    secondary: roseAccent,
  ),
  appBarTheme: const AppBarTheme(
    backgroundColor: Color(0xFF1F1F1F),
    foregroundColor: Colors.white,
  ),
);

