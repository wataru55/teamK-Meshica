import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';

/// ログイン画面上部の写真ヒーローとブランドロゴを表示します。
class LoginHeroSection extends StatelessWidget {
  const LoginHeroSection({required this.height, super.key});

  static const _imageAssetPath = 'assets/images/login_hero.png';
  static const _waveHeight = 64.0;

  final double height;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final safeTop = MediaQuery.viewPaddingOf(context).top;
    final logoTop = safeTop == 0 ? 40.0 : safeTop + 20;

    return SizedBox(
      height: height,
      child: Stack(
        fit: StackFit.expand,
        children: [
          Image.asset(_imageAssetPath, fit: BoxFit.cover),
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Color(0x99000000),
                  Color(0x33000000),
                  Color(0x66000000),
                ],
                stops: [0, 0.5, 1],
              ),
            ),
          ),
          Positioned(top: logoTop, left: 0, right: 0, child: const _Logo()),
          Positioned(
            left: 0,
            right: 0,
            bottom: -1,
            height: _waveHeight,
            child: CustomPaint(
              painter: _HeroWavePainter(color: colors.loginBackground),
            ),
          ),
        ],
      ),
    );
  }
}

class _Logo extends StatelessWidget {
  const _Logo();

  @override
  Widget build(BuildContext context) {
    final logoStyle = Theme.of(context).textTheme.titleLarge?.copyWith(
      color: Colors.white,
      height: 40 / 30,
      shadows: const [
        Shadow(
          color: Color(0x2E000000),
          blurRadius: 4,
          offset: Offset(0, 3),
        ),
      ],
    );

    return Center(
      child: Text(
        context.t.common.brandName,
        style:
            logoStyle ??
            const TextStyle(
              color: Colors.white,
              fontSize: 30,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: -0.8,
              height: 40 / 30,
              shadows: [
                Shadow(
                  color: Color(0x2E000000),
                  blurRadius: 4,
                  offset: Offset(0, 3),
                ),
              ],
            ),
      ),
    );
  }
}

class _HeroWavePainter extends CustomPainter {
  const _HeroWavePainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, size.height * 0.32)
      ..cubicTo(
        size.width * 0.18,
        size.height * 0.78,
        size.width * 0.39,
        size.height * 0.82,
        size.width * 0.59,
        size.height * 0.58,
      )
      ..cubicTo(
        size.width * 0.76,
        size.height * 0.37,
        size.width * 0.87,
        size.height * 0.05,
        size.width,
        size.height * 0.29,
      )
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.fill,
    );
  }

  @override
  bool shouldRepaint(covariant _HeroWavePainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
