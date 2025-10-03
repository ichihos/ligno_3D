import 'package:flutter/material.dart';
import 'package:model_viewer_plus/model_viewer_plus.dart';
import 'dart:math' as math;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'LignoSat Viewer',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: const Color(0xFF0A0E27),
      ),
      home: const SatelliteViewerScreen(),
    );
  }
}

class SatelliteViewerScreen extends StatefulWidget {
  const SatelliteViewerScreen({super.key});

  @override
  State<SatelliteViewerScreen> createState() => _SatelliteViewerScreenState();
}

class _SatelliteViewerScreenState extends State<SatelliteViewerScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  bool _autoRotate = true;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 20),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 星空背景
          const SpaceBackground(),

          // グラデーションオーバーレイ
          Container(
            decoration: BoxDecoration(
              gradient: RadialGradient(
                center: Alignment.center,
                radius: 1.0,
                colors: [
                  Colors.transparent,
                  const Color(0xFF0A0E27).withOpacity(0.3),
                ],
              ),
            ),
          ),

          // 3Dモデルビューア
          Center(
            child: Container(
              constraints: const BoxConstraints(maxWidth: 900, maxHeight: 700),
              margin: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.blue.withOpacity(0.3),
                    blurRadius: 30,
                    spreadRadius: 5,
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: ModelViewer(
                  key: ValueKey(_autoRotate),
                  src: 'assets/assets/ligno_app_CG.glb',
                  alt: 'Ligno Satellite 3D Model',
                  autoRotate: _autoRotate,
                  autoRotateDelay: 0,
                  rotationPerSecond: '30deg',
                  cameraControls: true,
                  touchAction: TouchAction.panY,
                  backgroundColor: Colors.transparent,
                  shadowIntensity: 1.0,
                  shadowSoftness: 0.5,
                  exposure: 1.2,
                  ar: false,
                  loading: Loading.eager,
                ),
              ),
            ),
          ),

          // タイトルとインフォメーション
          Positioned(
            left: 0,
            right: 0,
            child: Column(
              children: [
                Text(
                  'LIGNOSAT',
                  style: TextStyle(
                    fontSize: 42,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 8,
                    shadows: [
                      Shadow(
                        color: Colors.blue.withOpacity(0.8),
                        blurRadius: 20,
                      ),
                    ],
                  ),
                ),
                Text(
                  'World First Wooden Satellite',
                  style: TextStyle(
                    fontSize: 16,
                    color: Colors.white.withOpacity(0.7),
                    letterSpacing: 3,
                  ),
                ),
              ],
            ),
          ),

          // 自動回転トグル
          Positioned(
            top: 40,
            right: 30,
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.black.withOpacity(0.5),
                borderRadius: BorderRadius.circular(30),
                border: Border.all(
                  color: Colors.blue.withOpacity(0.3),
                  width: 1,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.rotate_right,
                    color: Colors.white.withOpacity(0.8),
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Switch(
                    value: _autoRotate,
                    onChanged: (value) {
                      setState(() {
                        _autoRotate = value;
                      });
                    },
                    activeColor: Colors.blue,
                    activeTrackColor: Colors.blue.withOpacity(0.5),
                    inactiveThumbColor: Colors.grey,
                    inactiveTrackColor: Colors.grey.withOpacity(0.3),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// 星空背景ウィジェット
class SpaceBackground extends StatelessWidget {
  const SpaceBackground({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(painter: StarfieldPainter(), child: Container());
  }
}

class StarfieldPainter extends CustomPainter {
  final math.Random random = math.Random(42);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = Colors.white;

    // 星を描画
    for (int i = 0; i < 200; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 1.5 + 0.5;
      final opacity = random.nextDouble() * 0.7 + 0.3;

      paint.color = Colors.white.withOpacity(opacity);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }

    // いくつかの大きな星を追加
    for (int i = 0; i < 30; i++) {
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      final radius = random.nextDouble() * 2 + 1.5;

      // グロー効果
      paint.color = Colors.blue.withOpacity(0.3);
      canvas.drawCircle(Offset(x, y), radius * 3, paint);

      paint.color = Colors.white.withOpacity(0.9);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
