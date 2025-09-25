import 'package:flutter/material.dart';
import 'home_screen.dart';
import 'login_screen.dart';
import '../utils/auth_manager.dart';
import '../api/api_service.dart'; // Import ApiService

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkLoginStatus();
  }

  Future<void> _checkLoginStatus() async {
    await Future.delayed(const Duration(seconds: 1));
    final User? user = await AuthManager.getUser();

    if (mounted) {
      if (user != null) {
        // Jika user ada, buat instance ApiService, set token, dan kirim ke HomeScreen
        final apiService = ApiService();
        apiService.setToken(user.token);
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => HomeScreen(apiService: apiService)),
        );
      } else {
        // Jika belum, pergi ke LoginScreen
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (context) => const LoginScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 20),
            Text('Memuat aplikasi...'),
          ],
        ),
      ),
    );
  }
}
