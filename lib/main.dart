import 'package:flowweb/screens/dynamic_screen.dart';
import 'package:flowweb/screens/dynamic_screen_two.dart';
import 'package:flowweb/screens/lambda_worker_creation.dart';
import 'package:flowweb/screens/workflow/controller/app_controller.dart';
import 'package:flowweb/screens/workflow/po_screen.dart';
import 'package:flowweb/screens/workflow/po_second_screen.dart';
import 'package:flowweb/screens/workflow/po_third_screen.dart' hide WorkflowShell;
import 'package:flowweb/screens/workflow/presentation/dashboard_shell_screen.dart';
import 'package:flowweb/screens/workflow/presentation/login_screen.dart';
import 'package:flowweb/screens/workflow/service/auth_service.dart';
import 'package:flowweb/screens/workflow/service/workflow_service.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'core/colors.dart';
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.dark);

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  Get.put(AuthService(), permanent: true);
  Get.put(WorkflowApiService(), permanent: true);
  Get.put(AppController(), permanent: true);
  runApp(const WorkflowErpApp());
}

class WorkflowErpApp extends StatelessWidget {
  const WorkflowErpApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'FlowForge ERP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        //textTheme: GoogleFonts.interTextTheme(),
        colorSchemeSeed: Colors.amber,
      ),
      initialRoute: '/login',
      getPages: [
        GetPage(name: '/login', page: () => const LoginScreen()),
        GetPage(name: '/signup', page: () => const SignupScreen()),
        GetPage(name: '/dashboard', page: () => const DashboardShell()),
      ],
    );
  }
}


// void main() {
//   runApp(const MyApp());
// }


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ERP',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF3B82F6), // Vibrant Modern Blue
          primary: const Color(0xFF1E3A8A),  // Deep Navy Primary
          secondary: const Color(0xFF06B6D4), // Cyan Accent
          surface: const Color(0xFFF8FAFC),
        ),
        scaffoldBackgroundColor: const Color(0xFFF1F5F9),
        fontFamily: 'Roboto',
      ),
      // theme: lightTheme,
      // darkTheme: darkTheme,
      // themeMode: currentMode, // Listens for dark/light changes
      //home: const DynamicLambdaFlowScreen(),
      //home: const DynamicPayloadApp(),
      // home: const WorkflowApp(),
      home: const DynamicWorkflowApp1(),
    );
    // return ValueListenableBuilder<ThemeMode>(
    //   valueListenable: themeNotifier,
    //   builder: (_, ThemeMode currentMode, __) {
    //     return MaterialApp(
    //       title: 'ERP',
    //       debugShowCheckedModeBanner: false,
    //   theme: ThemeData(
    //     useMaterial3: true,
    //     colorScheme: ColorScheme.fromSeed(
    //       seedColor: const Color(0xFF3B82F6), // Vibrant Modern Blue
    //       primary: const Color(0xFF1E3A8A),  // Deep Navy Primary
    //       secondary: const Color(0xFF06B6D4), // Cyan Accent
    //       surface: const Color(0xFFF8FAFC),
    //     ),
    //     scaffoldBackgroundColor: const Color(0xFFF1F5F9),
    //     fontFamily: 'Roboto',
    //   ),
    //      // theme: lightTheme,
    //      // darkTheme: darkTheme,
    //      // themeMode: currentMode, // Listens for dark/light changes
    //       //home: const DynamicLambdaFlowScreen(),
    //       //home: const DynamicPayloadApp(),
    //      // home: const WorkflowApp(),
    //       home: const WorkflowShellThree(),
    //     );
    //   },
    // );
  }
  }



//Custom Color Constants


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

