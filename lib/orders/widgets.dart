import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'theme.dart';

/// Header: back button, centred title (design: .topbar)
class TopBar extends StatelessWidget {
  final String title;
  final VoidCallback? onBack;
  const TopBar(this.title, {super.key, this.onBack});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 6, 16, 10),
        child: Row(children: [
          SizedBox(
            width: 36,
            height: 36,
            child: onBack == null
                ? null
                : IconButton(
                    padding: EdgeInsets.zero,
                    onPressed: onBack,
                    icon: const Icon(Icons.arrow_back, size: 22, color: C.ink)),
          ),
          Expanded(
              child: Text(title,
                  textAlign: TextAlign.center,
                  style: ts(17, w: FontWeight.w700, spacing: -0.4))),
          const SizedBox(width: 36),
        ]),
      );
}

/// Text field (design: .input) with error text underneath.
class AppField extends StatefulWidget {
  final TextEditingController controller;
  final String hint;
  final String? error;
  final TextInputType? keyboardType;
  final bool password;
  final List<TextInputFormatter>? formatters;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  const AppField({
    super.key,
    required this.controller,
    required this.hint,
    this.error,
    this.keyboardType,
    this.password = false,
    this.formatters,
    this.onChanged,
    this.onSubmitted,
  });
  @override
  State<AppField> createState() => _AppFieldState();
}

class _AppFieldState extends State<AppField> {
  final FocusNode _focus = FocusNode();
  bool _hidden = true;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hasErr = widget.error != null;
    final borderColor = hasErr ? C.err : (_focus.hasFocus ? C.ink : C.line);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        decoration: BoxDecoration(
          color: hasErr ? C.errBg : Colors.white,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(width: 1.5, color: borderColor),
        ),
        child: Row(children: [
          Expanded(
            child: TextField(
              focusNode: _focus,
              controller: widget.controller,
              keyboardType: widget.keyboardType,
              obscureText: widget.password && _hidden,
              inputFormatters: widget.formatters,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              cursorColor: C.ink,
              style: ts(14),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                hintText: widget.hint,
                hintStyle: ts(14, color: C.muted),
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ),
          if (widget.password)
            GestureDetector(
              onTap: () => setState(() => _hidden = !_hidden),
              child: const Icon(Icons.visibility_outlined,
                  size: 20, color: C.muted),
            ),
        ]),
      ),
      if (hasErr)
        Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(widget.error!, style: ts(11, color: C.err)),
        ),
    ]);
  }
}

enum BtnKind { black, yellow }

/// Big rounded button (design: .btn and .btn.soft)
class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback onPressed;
  final BtnKind kind;
  const AppButton(this.label,
      {super.key, required this.onPressed, this.kind = BtnKind.black});

  @override
  Widget build(BuildContext context) {
    final black = kind == BtnKind.black;
    return SizedBox(
      width: double.infinity,
      child: Material(
        color: black ? C.ink : C.yellow,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onPressed,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
                child: Text(label,
                    style: ts(14,
                        w: FontWeight.w600,
                        color: black ? Colors.white : C.ink))),
          ),
        ),
      ),
    );
  }
}

/// Bottom area holding the buttons (design: .footer)
class Footer extends StatelessWidget {
  final List<Widget> children;
  const Footer({super.key, required this.children});
  @override
  Widget build(BuildContext context) => Container(
        color: C.bg,
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        child: SafeArea(
          top: false,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            for (int i = 0; i < children.length; i++) ...[
              if (i > 0) const SizedBox(height: 10),
              children[i],
            ]
          ]),
        ),
      );
}

/// Section heading (design: h3)
class H3 extends StatelessWidget {
  final String text;
  const H3(this.text, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 18, bottom: 10),
        child: Text(text, style: ts(15, w: FontWeight.w700, spacing: -0.4)),
      );
}

/// White circle with emoji (design: .round)
class RoundIcon extends StatelessWidget {
  final String emoji;
  final double size;
  final Color color;
  const RoundIcon(this.emoji,
      {super.key, this.size = 22, this.color = Colors.white});
  @override
  Widget build(BuildContext context) => Container(
        width: 40,
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        child: Text(emoji, style: TextStyle(fontSize: size)),
      );
}

/// Map card from the design (SVG redrawn with CustomPainter)
class MapView extends StatelessWidget {
  const MapView({super.key});
  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: SizedBox(
          height: 200,
          width: double.infinity,
          child: CustomPaint(painter: _MapPainter()),
        ),
      );
}

class _MapPainter extends CustomPainter {
  void _emoji(Canvas c, String e, Offset center, double size) {
    final tp = TextPainter(
        text: TextSpan(text: e, style: TextStyle(fontSize: size)),
        textDirection: TextDirection.ltr)
      ..layout();
    tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
  }

  void _dashed(Canvas c, Path p, Paint paint, double on, double off) {
    for (final m in p.computeMetrics()) {
      double d = 0;
      while (d < m.length) {
        c.drawPath(m.extractPath(d, math.min(d + on, m.length)), paint);
        d += on + off;
      }
    }
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0xFFE7EFEB));
    // viewBox 350x200, "slice" = cover
    final s = math.max(size.width / 350, size.height / 200);
    canvas.save();
    canvas.translate((size.width - 350 * s) / 2, (size.height - 200 * s) / 2);
    canvas.scale(s);

    final water = Path()
      ..moveTo(-10, 150)
      ..quadraticBezierTo(90, 120, 150, 165)
      ..quadraticBezierTo(210, 210, 360, 130)
      ..lineTo(360, 210)
      ..lineTo(-10, 210)
      ..close();
    canvas.drawPath(water, Paint()..color = const Color(0xFFBFE0E8));

    final road = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.stroke
      ..strokeWidth = 9;
    canvas.drawLine(const Offset(0, 50), const Offset(350, 50), road);
    canvas.drawLine(const Offset(0, 105), const Offset(350, 80), road);
    canvas.drawLine(const Offset(70, 0), const Offset(70, 200), road);
    canvas.drawLine(const Offset(190, 0), const Offset(230, 200), road);
    canvas.drawLine(const Offset(290, 0), const Offset(290, 200), road);

    final route = Path()
      ..moveTo(70, 50)
      ..lineTo(190, 50)
      ..lineTo(212, 103);
    _dashed(
        canvas,
        route,
        Paint()
          ..color = C.ink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
        8,
        6);

    canvas.drawCircle(const Offset(70, 50), 13, Paint()..color = Colors.white);
    _emoji(canvas, '🍔', const Offset(70, 50), 16);
    canvas.drawCircle(const Offset(212, 103), 14, Paint()..color = C.ink);
    canvas.drawCircle(const Offset(212, 103), 5, Paint()..color = Colors.white);
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Dashed horizontal line (summary total divider)
class DashedLine extends StatelessWidget {
  const DashedLine({super.key});
  @override
  Widget build(BuildContext context) => SizedBox(
        height: 1,
        width: double.infinity,
        child: CustomPaint(painter: _DashPainter()),
      );
}

class _DashPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = C.dash
      ..strokeWidth = 1;
    double x = 0;
    while (x < size.width) {
      canvas.drawLine(Offset(x, 0), Offset(math.min(x + 4, size.width), 0), p);
      x += 7;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Bottom navigation bar (design: .nav) with yellow active pill
class BottomNav extends StatelessWidget {
  final int selected;
  final int unread;
  final ValueChanged<int> onTap;
  const BottomNav(
      {super.key,
      required this.selected,
      required this.unread,
      required this.onTap});

  static const _labels = ['Home', 'Menu', 'Messages', 'Cart', 'Profile'];
  static const _icons = [
    Icons.home_outlined,
    Icons.receipt_long_outlined,
    Icons.chat_bubble_outline,
    Icons.shopping_cart_outlined,
    Icons.person_outline,
  ];

  @override
  Widget build(BuildContext context) => Container(
        color: Colors.white,
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 4),
        child: SafeArea(
          top: false,
          child: Row(children: [
            for (int i = 0; i < 5; i++)
              Expanded(
                child: InkWell(
                  borderRadius: BorderRadius.circular(20),
                  onTap: () => onTap(i),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    decoration: BoxDecoration(
                      color: i == selected ? C.yellow : Colors.transparent,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      Stack(clipBehavior: Clip.none, children: [
                        Icon(_icons[i],
                            size: 22,
                            color: i == selected ? C.ink : C.navOff),
                        if (i == 2 && unread > 0)
                          Positioned(
                            top: -6,
                            right: -12,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 5, vertical: 1),
                              decoration: BoxDecoration(
                                  color: C.ink,
                                  borderRadius: BorderRadius.circular(9)),
                              child: Text('$unread',
                                  style: ts(9, color: C.yellow)),
                            ),
                          ),
                      ]),
                      const SizedBox(height: 3),
                      Text(_labels[i],
                          style: ts(10,
                              w: i == selected
                                  ? FontWeight.w700
                                  : FontWeight.w400,
                              color: i == selected ? C.ink : C.navOff)),
                    ]),
                  ),
                ),
              ),
          ]),
        ),
      );
}

/// Small dark message at the bottom (design: .toast)
void toast(BuildContext context, String message) {
  final sm = ScaffoldMessenger.of(context);
  sm.hideCurrentSnackBar();
  sm.showSnackBar(SnackBar(
    content: Text(message,
        textAlign: TextAlign.center, style: ts(12, color: Colors.white)),
    backgroundColor: const Color(0xFF14211C),
    behavior: SnackBarBehavior.floating,
    duration: const Duration(seconds: 2),
    margin: const EdgeInsets.fromLTRB(50, 0, 50, 90),
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
  ));
}
