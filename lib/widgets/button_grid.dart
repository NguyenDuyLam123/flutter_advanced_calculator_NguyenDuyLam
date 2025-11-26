import 'package:flutter/material.dart';
import 'calc_button.dart';

class ButtonGrid extends StatelessWidget {
  final List<List<String>> rows;
  final void Function(String) onPressed;
  final Map<String, Color>? bgOverrides;
  final Map<String, Color>? fgOverrides;

  const ButtonGrid({super.key, required this.rows, required this.onPressed, this.bgOverrides, this.fgOverrides});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: rows.map((row) {
        return Expanded(
          child: Row(
            children: row.map((label) {
              final Color bg = bgOverrides?[label] ?? Theme.of(context).cardColor;
              final Color fg = fgOverrides?[label] ?? Theme.of(context).textTheme.bodyLarge?.color ?? Colors.black;
              return Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(6.0),
                  child: CalcButton(
                    text: label,
                    onTap: () => onPressed(label),
                    bg: bg,
                    fg: fg,
                  ),
                ),
              );
            }).toList(),
          ),
        );
      }).toList(),
    );
  }
}
