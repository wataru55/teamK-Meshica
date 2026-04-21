part of '../matchmaking_page.dart';

/// マッチ枠が空状態からプロフィール画像へ埋まる変化を描くスロットです。
class _AnimatedMatchProfileSlot extends StatelessWidget {
  const _AnimatedMatchProfileSlot({
    required this.size,
    required this.fillProgress,
    required this.imageUrl,
  });

  final double size;
  final double fillProgress;
  final String imageUrl;

  @override
  Widget build(BuildContext context) {
    final placeholderOpacity = 1 - Curves.easeIn.transform(fillProgress);
    final avatarOpacity = Curves.easeOut.transform(fillProgress);

    return SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Opacity(
            opacity: placeholderOpacity,
            child: Transform.scale(
              scale: 1 - (fillProgress * 0.08),
              child: _EmptyProfileSlot(size: size),
            ),
          ),
          Opacity(
            opacity: avatarOpacity,
            child: Transform.scale(
              scale: 0.86 + (fillProgress * 0.14),
              child: ProfileImageIcon(size: size, imageUrl: imageUrl),
            ),
          ),
        ],
      ),
    );
  }
}

/// 未参加メンバー枠を示す、点線のプレースホルダースロットです。
class _EmptyProfileSlot extends StatelessWidget {
  const _EmptyProfileSlot({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scale = size / 64;

    return SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.surfaceMuted.withValues(alpha: 0.82),
          shape: BoxShape.circle,
        ),
        child: CustomPaint(
          painter: _DashedCirclePainter(
            color: colors.fieldIcon.withValues(alpha: 0.42),
            strokeWidth: 2 * scale,
            dashLength: 6 * scale,
            gapLength: 4 * scale,
          ),
          child: Center(
            child: Icon(
              Icons.person_outline_rounded,
              size: 18 * scale,
              color: colors.fieldIcon.withValues(alpha: 0.56),
            ),
          ),
        ),
      ),
    );
  }
}

/// 各プロフィール枠の配置位置と表示タイミングを表す定義データです。
@immutable
class _MatchProfileSlotSpec {
  const _MatchProfileSlotSpec({
    required this.vertexIndex,
    required this.fillStart,
    required this.fillEnd,
    required this.imageUrl,
  });

  final int vertexIndex;
  final double fillStart;
  final double fillEnd;
  final String imageUrl;
}

/// 空きスロットの円形点線ボーダーを描画する CustomPainter です。
class _DashedCirclePainter extends CustomPainter {
  const _DashedCirclePainter({
    required this.color,
    required this.strokeWidth,
    required this.dashLength,
    required this.gapLength,
  });

  final Color color;
  final double strokeWidth;
  final double dashLength;
  final double gapLength;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    final radius = math.min(size.width, size.height) / 2 - (strokeWidth / 2);
    final rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: radius,
    );
    final circumference = 2 * math.pi * radius;
    final step = dashLength + gapLength;

    for (double distance = 0; distance < circumference; distance += step) {
      final startAngle = distance / radius;
      final sweepAngle = math.min(dashLength / radius, step / radius);
      canvas.drawArc(rect, startAngle, sweepAngle, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _DashedCirclePainter other) {
    return color != other.color ||
        strokeWidth != other.strokeWidth ||
        dashLength != other.dashLength ||
        gapLength != other.gapLength;
  }
}
