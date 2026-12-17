import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Слегка уменьшает [child], пока на нём держат палец.
/// Жесты не перехватывает: нажатие по-прежнему обрабатывает сам child.
class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.scale = 0.96, this.enabled = true});

  final Widget child;
  final double scale;
  final bool enabled;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  Offset? _down;

  void _release() {
    if (_down != null) setState(() => _down = null);
  }

  @override
  Widget build(BuildContext context) => Listener(
    onPointerDown: (e) {
      if (widget.enabled) setState(() => _down = e.position);
    },
    onPointerMove: (e) {
      // Начался скролл: это уже не нажатие.
      if (_down != null && (e.position - _down!).distance > kTouchSlop) _release();
    },
    onPointerUp: (_) => _release(),
    onPointerCancel: (_) => _release(),
    child: AnimatedScale(
      scale: _down == null ? 1 : widget.scale,
      duration: motion(context, _down == null ? 240 : 90),
      curve: Curves.easeOutCubic,
      child: widget.child,
    ),
  );
}
