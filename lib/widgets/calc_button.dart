import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class CalcButton extends StatefulWidget {
  final String text;
  final VoidCallback onTap;
  final Color bg;
  final Color fg;
  final double radius;
  final double fontSize;
  final bool haptic;

  const CalcButton({super.key, required this.text, required this.onTap, required this.bg, required this.fg, this.radius = 16, this.fontSize = 20, this.haptic = false});

  @override
  State<CalcButton> createState() => _CalcButtonState();
}

class _CalcButtonState extends State<CalcButton> with SingleTickerProviderStateMixin {
  late AnimationController _c;
  late Animation<double> _scale;

  @override
  void initState() {
    _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 120), lowerBound: 0.0, upperBound: 0.06);
    _scale = Tween<double>(begin: 1.0, end: 0.94).animate(CurvedAnimation(parent: _c, curve: Curves.easeOut));
    super.initState();
  }

  void _onTapDown(TapDownDetails d) {
    _c.forward();
    if (widget.haptic) HapticFeedback.lightImpact();
  }
  void _onTapUp(TapUpDetails d) {
    _c.reverse();
  }
  void _onTapCancel() {
    _c.reverse();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        return Transform.scale(
          scale: _scale.value,
          child: Material(
            color: widget.bg,
            borderRadius: BorderRadius.circular(widget.radius),
            child: InkWell(
              borderRadius: BorderRadius.circular(widget.radius),
              onTap: widget.onTap,
              onTapDown: _onTapDown,
              onTapUp: _onTapUp,
              onTapCancel: _onTapCancel,
              child: Container(
                alignment: Alignment.center,
                child: Text(widget.text, style: TextStyle(color: widget.fg, fontSize: widget.fontSize, fontWeight: FontWeight.w600)),
              ),
            ),
          ),
        );
      },
    );
  }
}
