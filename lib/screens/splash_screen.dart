import 'package:flutter/material.dart';
// ...existing imports...

class SplashScreen extends StatefulWidget {
  const SplashScreen({Key? key}) : super(key: key);

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with TickerProviderStateMixin {
  late final AnimationController _logoController;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;

  late final AnimationController _tagController;
  late final Animation<Offset> _tagOffset;

  late final AnimationController _loaderController;

  @override
  void initState() {
    super.initState();

    // Logo scale + fade
    _logoController = AnimationController(vsync: this, duration: Duration(milliseconds: 900));
    _logoScale = Tween<double>(begin: 0.8, end: 1.0).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeOutBack));
    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(CurvedAnimation(parent: _logoController, curve: Curves.easeIn));

    // Tagline slide up
    _tagController = AnimationController(vsync: this, duration: Duration(milliseconds: 700));
    _tagOffset = Tween<Offset>(begin: Offset(0, 0.3), end: Offset.zero).animate(CurvedAnimation(parent: _tagController, curve: Curves.easeOut));

    // loader rotate (slow)
    _loaderController = AnimationController(vsync: this, duration: Duration(seconds: 4))..repeat();

    // sequence animations
    _logoController.forward().whenComplete(() => _tagController.forward());

    // After a short delay, perform auth check and navigate
    Future.delayed(const Duration(milliseconds: 1800), () async {
      await _checkLoginAndNavigate();
    });
  }

  @override
  void dispose() {
    _logoController.dispose();
    _tagController.dispose();
    _loaderController.dispose();
    super.dispose();
  }

  Future<void> _checkLoginAndNavigate() async {
    await Future.delayed(Duration(milliseconds: 600));
    // Guest mode: navigate to Home; login-required flows will redirect when needed.
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/home');
  }

  @override
  Widget build(BuildContext context) {
    final gradient = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [Color(0xFF7B1E1E), Color(0xFFA52A2A)],
    );

    return Scaffold(
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(gradient: gradient),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Animated logo (scale + fade)
              AnimatedBuilder(
                animation: _logoController,
                builder: (context, child) {
                  return Opacity(opacity: _logoFade.value, child: Transform.scale(scale: _logoScale.value, child: child));
                },
                child: Container(
                  width: 120,
                  height: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white,
                    boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 8, offset: Offset(0, 4))],
                  ),
                  child: Center(
                    child: Text('L', style: TextStyle(fontSize: 56, color: Color(0xFFFFD700), fontWeight: FontWeight.bold)),
                  ),
                ),
              ),

              SizedBox(height: 18),

              // Tagline slide up
              SlideTransition(
                position: _tagOffset,
                child: Text('Wholesale Spices & Dry Fruit Merchant', style: TextStyle(color: Colors.white, fontSize: 14)),
              ),

              SizedBox(height: 28),

              // slow rotating loader (subtle)
              RotationTransition(
                turns: _loaderController,
                child: Container(
                  width: 36,
                  height: 36,
                  child: CircularProgressIndicator(
                    color: Colors.white70,
                    strokeWidth: 3,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
