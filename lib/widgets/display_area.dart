import 'package:flutter/material.dart';

class DisplayArea extends StatefulWidget {
  final String equation;
  final String display;
  final VoidCallback onSwipeDelete;
  final VoidCallback? onLongPressClear; // hook to clear history if desired
  const DisplayArea({super.key, required this.equation, required this.display, required this.onSwipeDelete, this.onLongPressClear});

  @override
  State<DisplayArea> createState() => _DisplayAreaState();
}

class _DisplayAreaState extends State<DisplayArea> {
  double fontSize = 36;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onHorizontalDragEnd: (_) => widget.onSwipeDelete(),
      onLongPress: widget.onLongPressClear,
      onScaleUpdate: (details) {
        setState(() {
          fontSize = (fontSize * details.scale).clamp(20.0, 72.0);
        });
      },
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).cardColor,
          borderRadius: BorderRadius.circular(24),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(widget.equation, style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: 8),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              reverse: true,
              child: Text(widget.display, style: TextStyle(fontSize: fontSize, fontWeight: FontWeight.w500)),
            ),
          ],
        ),
      ),
    );
  }
}
