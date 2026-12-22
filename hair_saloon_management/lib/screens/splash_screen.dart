
import 'dart:async';
import 'package:flutter/material.dart';

import '../auth/auth_gate.dart';
import '../core/app_constants.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );

    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeIn,
    );

    _scaleAnimation = Tween<double>(
      begin: 0.7,
      end: 1.0,
    ).animate(CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOutBack,
    ));

    _controller.forward();

    Timer(const Duration(seconds: 3), () {
      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const AuthGate(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: canvas,
      body: Center(
        child: FadeTransition(
          opacity: _fadeAnimation,
          child: ScaleTransition(
            scale: _scaleAnimation,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [

                // Salon Logo
                Container(
                  height: 115,
                  width: 115,
                  decoration: BoxDecoration(
                   color: brand.withValues(alpha: 0.12),
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: brand,
                      width: 1.5,
                    ),
                  ),
                  child: Icon(
                    Icons.content_cut_rounded,
                    size: 55,
                    color: brand,
                  ),
                ),

                const SizedBox(height: 28),

                // Salon Name
                const Text(
                  'GLAMOUR',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 5,
                    color: Color(0xFF292321),
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'S T U D I O',
                  style: TextStyle(
                    fontSize: 15,
                    letterSpacing: 5,
                    fontWeight: FontWeight.w500,
                    color: Color(0xFF9B765B),
                  ),
                ),

                const SizedBox(height: 18),

                Container(
                  height: 1,
                  width: 90,
                  color: brand,
                ),

                const SizedBox(height: 18),

                const Text(
                  'BEAUTY • STYLE • ELEGANCE',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 2,
                    color: Color(0xFF8A817B),
                  ),
                ),

                const SizedBox(height: 65),

                SizedBox(
                  width: 30,
                  height: 30,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: brand,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
