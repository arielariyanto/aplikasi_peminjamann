import 'package:aplikasi_peminjamann/screen/user/home_screens.dart';
import 'package:aplikasi_peminjamann/screen/user/main_navigation.dart';
import 'package:flutter/material.dart';
import 'package:aplikasi_peminjamann/screen/user/splash_screens.dart';
import 'package:aplikasi_peminjamann/screen/auth/signIn_screens.dart';
import 'package:aplikasi_peminjamann/screen/auth/signup_screens.dart';
import 'package:aplikasi_peminjamann/screen/auth/profile_screens.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'PAP - Peminjaman Alat',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C3AED)),
      ),
      home: const SplashScreen(), // ⬅️ mulai dari SplashScreen
      routes: {
        "/home": (_) => MainNavigation(),
        "/signIn": (context) => const SignInScreen(),
        "/signUp": (context) => SignUpScreen(),
        "/profileScreen": (context) {
          final uid = ModalRoute.of(context)!.settings.arguments.toString();
          return ProfileScreen(uid: uid);
        },
        "/dashboard": (_) => const MainNavigation(),
      },
    );
  }
}


// import 'package:aplikasi_peminjamann/screen/admin/admin_dashboard_screen.dart';
// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';
// // import 'package:aplikasi_peminjamann/test_firestore.dart';


// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Aplikasi Peminjaman',
//       theme: ThemeData(primarySwatch: Colors.blue),
//       home: const AdminDashboardScreen(), // langsung masuk admin panel
//     );
//   }
// }


//test firebase
// import 'package:flutter/material.dart';
// import 'package:firebase_core/firebase_core.dart';
// import 'firebase_options.dart';

// void main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   await Firebase.initializeApp(
//     options: DefaultFirebaseOptions.currentPlatform,
//   );
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       title: 'PAP App',
//       debugShowCheckedModeBanner: false,
//       home: Scaffold(
//         appBar: AppBar(title: const Text('Firebase Connected!')),
//         body: const Center(child: Text('Mantap Ariel 🚀')),
//       ),
//     );
//   }
// }



// import 'package:flutter/material.dart';
// import 'package:aplikasi_peminjamann/screen/splash_screens.dart';

// Future<void> main() async {
//   WidgetsFlutterBinding.ensureInitialized();
//   runApp(const MyApp());
// }

// class MyApp extends StatelessWidget {
//   const MyApp({super.key});

//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Aplikasi Peminjaman',
//       theme: ThemeData(primarySwatch: Colors.blue),
//       home: const SplashScreen(), // langsung ke splash screen
//     );
//   }
// }