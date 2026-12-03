import 'package:flutter/material.dart';

const _gold = Color(0xFFCBC263);

class BrandPanel extends StatelessWidget {
  final bool compact;
  const BrandPanel({super.key, this.compact = false});

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: const BoxDecoration(gradient: LinearGradient(
      begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [Color(0xFF244632), Color(0xFF102C23)],
    )),
    child: CustomPaint(painter: _GridPainter(), child: Padding(
      padding: EdgeInsets.all(compact ? 24 : 48),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        if (!compact) const SizedBox(height: 48),
        Icon(Icons.account_balance_outlined, size: compact ? 36 : 72, color: _gold),
        const SizedBox(height: 24),
        const Text('NYAMIRA LAW COURTS', textAlign: TextAlign.center,
          style: TextStyle(color: _gold, fontSize: 12, letterSpacing: 3, fontWeight: FontWeight.w600)),
        const SizedBox(height: 18),
        Text('Every file.\nA clear trail.', textAlign: TextAlign.center,
          style: TextStyle(color: Colors.white, fontSize: compact ? 28 : 44, height: 1.15, fontWeight: FontWeight.w700)),
        if (!compact) ...[
          const SizedBox(height: 24),
          const Text('A simpler way to locate, track, and manage\nphysical court records.',
            textAlign: TextAlign.center, style: TextStyle(color: Color(0xFFC6D3C9), fontSize: 16, height: 1.7)),
          const SizedBox(height: 52),
          const Wrap(spacing: 20, runSpacing: 12, alignment: WrapAlignment.center, children: [
            _Feature(Icons.folder_outlined, 'Organized records'),
            _Feature(Icons.route_outlined, 'Movement history'),
          ]),
          const SizedBox(height: 64),
          const Text('CRMS  /  COURT RECORDS MANAGEMENT SYSTEM', textAlign: TextAlign.center,
            style: TextStyle(color: _gold, fontSize: 10, letterSpacing: 2)),
        ],
      ]),
    )),
  );
}

class _Feature extends StatelessWidget {
  final IconData icon;
  final String label;
  const _Feature(this.icon, this.label);

  @override
  Widget build(BuildContext context) => Row(mainAxisSize: MainAxisSize.min, children: [
    Icon(icon, size: 18, color: _gold), const SizedBox(width: 8),
    Text(label, style: const TextStyle(color: Color(0xFFC6D3C9), fontSize: 12)),
  ]);
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0x08FFFFFF)..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 64) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 0; y < size.height; y += 64) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
