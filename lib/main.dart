import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'dart:math';

import 'package:lottie/lottie.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Shake for Motivation',
      theme: ThemeData(primarySwatch: Colors.purple, fontFamily: 'Arial'),
      home: MotivationalQuotesPage(),
    );
  }
}

class MotivationalQuotesPage extends StatefulWidget {
  const MotivationalQuotesPage({super.key});

  @override
  _MotivationalQuotesPageState createState() => _MotivationalQuotesPageState();
}

class _MotivationalQuotesPageState extends State<MotivationalQuotesPage>
    with SingleTickerProviderStateMixin {
  static const EventChannel _shakeChannel = EventChannel(
    'com.example.shaking_using_native_kotlin/sensor',
  );

  StreamSubscription? _shakeSubscription;

  // قائمة الـ Quotes
  final List<String> _quotes = [
    "النجاح هو الانتقال من فشل إلى فشل دون فقدان الحماس 💪",
    "التعليم هو أقوى سلاح يمكنك استخدامه لتغيير العالم 📚",
    "ابدأ من حيث أنت، استخدم ما لديك، افعل ما تستطيع 🚀",
    "الطريقة الوحيدة للقيام بعمل عظيم هي أن تحب ما تفعله ❤️",
    "لا تشاهد الساعة، افعل ما تفعله، استمر ⏰",
    "المستقبل ملك لأولئك الذين يؤمنون بجمال أحلامهم ✨",
    "التعلم لا ينضب أبداً، والعقل لا يشيخ أبداً 🧠",
    "كل إنجاز عظيم بدأ بقرار المحاولة 🎯",
  ];

  String _currentQuote = "هز الموبايل للحصول على quote!";
  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      duration: Duration(milliseconds: 600),
      vsync: this,
    );

    _scaleAnimation = Tween<double>(begin: 0.5, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.elasticOut),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeIn),
    );

    _startListening();
  }

  void _startListening() {
    _shakeSubscription = _shakeChannel.receiveBroadcastStream().listen(
      (dynamic event) {
        print('Shake detected! Force: ${event['force']}');
        _showRandomQuote();
      },
      onError: (dynamic error) {
        print('error: ${error.message}');
      },
    );
  }

  void _showRandomQuote() {
    final random = Random();

    final newQuote = _quotes[random.nextInt(_quotes.length)];

    setState(() {
      _currentQuote = newQuote;
    });

    _animationController.reset();
    _animationController.forward();

    HapticFeedback.mediumImpact();
  }

  @override
  void dispose() {
    _shakeSubscription?.cancel();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Colors.purple.shade400,
              Colors.blue.shade400,
              Colors.pink.shade300,
            ],
          ),
        ),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.all(24.0),
              child: Column(
                spacing: 20,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '✨ جرعة تحفيز ✨',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),

                  AnimatedBuilder(
                    animation: _animationController,
                    builder: (context, child) {
                      return Transform.scale(
                        scale: _scaleAnimation.value,
                        child: Opacity(
                          opacity: _fadeAnimation.value,
                          child: Container(
                            padding: EdgeInsets.all(32),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: .2),
                                  blurRadius: 20,
                                  offset: Offset(0, 10),
                                ),
                              ],
                            ),
                            child: Text(
                              _currentQuote,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.w500,
                                color: Colors.grey.shade800,
                                height: 1.5,
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),

                  SizedBox(height: 30),

                  Lottie.asset('assets/images/phone_tilt_animation.json'),

                  SizedBox(height: 20),

                  Text(
                    'هز موبايلك للحصول على quote جديد!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 18,
                      color: Colors.white,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
