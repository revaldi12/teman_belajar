import 'package:flutter/material.dart';

const blue = Color(0xFF0B63CE);
const darkBlue = Color(0xFF0757B8);
const softBlue = Color(0xFFEAF4FF);

class WaveBackground extends StatelessWidget {
  final Widget child;
  final bool imageOnRight;
  const WaveBackground({super.key, required this.child, this.imageOnRight = false});

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Positioned.fill(child: CustomPaint(painter: _WavePainter(imageOnRight))),
        Positioned(
          left: imageOnRight ? null : 90,
          right: imageOnRight ? 90 : null,
          bottom: 80,
          child: const BookIllustration(),
        ),
        child,
      ],
    );
  }
}

class _WavePainter extends CustomPainter {
  final bool reverse;
  _WavePainter(this.reverse);

  @override
  void paint(Canvas canvas, Size size) {
    final p1 = Paint()..color = const Color(0xFFDDEEFF).withOpacity(.85);
    final p2 = Paint()..color = const Color(0xFFEFF7FF).withOpacity(.95);

    final path1 = Path();
    if (!reverse) {
      path1.moveTo(0, size.height * .42);
      path1.cubicTo(size.width * .25, size.height * .28, size.width * .45, size.height * .55, size.width, size.height * .32);
      path1.lineTo(size.width, size.height);
      path1.lineTo(0, size.height);
    } else {
      path1.moveTo(size.width, size.height * .42);
      path1.cubicTo(size.width * .75, size.height * .28, size.width * .55, size.height * .55, 0, size.height * .32);
      path1.lineTo(0, size.height);
      path1.lineTo(size.width, size.height);
    }
    canvas.drawPath(path1, p1);

    final path2 = Path();
    path2.moveTo(0, size.height * .78);
    path2.cubicTo(size.width * .25, size.height * .65, size.width * .55, size.height * .88, size.width, size.height * .65);
    path2.lineTo(size.width, size.height);
    path2.lineTo(0, size.height);
    canvas.drawPath(path2, p2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class BookIllustration extends StatelessWidget {
  const BookIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 165,
      height: 135,
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          Positioned(bottom: 0, child: _book(110, 20, blue)),
          Positioned(bottom: 22, child: _book(128, 20, const Color(0xFF83C1FF))),
          Positioned(bottom: 44, child: _book(105, 20, darkBlue)),
          const Positioned(top: 0, child: Icon(Icons.local_florist, color: Color(0xFF74A9E8), size: 70)),
        ],
      ),
    );
  }

  Widget _book(double w, double h, Color c) {
    return Container(
      width: w,
      height: h,
      decoration: BoxDecoration(
        color: c,
        borderRadius: BorderRadius.circular(5),
        boxShadow: const [BoxShadow(color: Colors.black12, blurRadius: 8, offset: Offset(0, 4))],
      ),
      child: Align(
        alignment: Alignment.centerRight,
        child: Container(width: 18, color: Colors.white.withOpacity(.9)),
      ),
    );
  }
}

class TopLogo extends StatelessWidget {
  const TopLogo({super.key});

  @override
  Widget build(BuildContext context) {
    return const Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.school, color: blue, size: 26),
        SizedBox(width: 8),
        Text('TEMAN BELAJAR', style: TextStyle(color: blue, fontWeight: FontWeight.w800, fontSize: 15)),
      ],
    );
  }
}
