import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Controla a animação de shake em um [ShakeWidget].
class ShakeController extends ChangeNotifier {
  int _generation = 0;
  int get generation => _generation;

  void shake() {
    _generation++;
    notifyListeners();
  }
}

/// Aplica um deslocamento horizontal curto (shake) no [child].
class ShakeWidget extends StatefulWidget {
  final Widget child;
  final ShakeController controller;
  final double intensity;
  final Duration duration;

  const ShakeWidget({
    Key? key,
    required this.child,
    required this.controller,
    this.intensity = 10,
    this.duration = const Duration(milliseconds: 480),
  }) : super(key: key);

  @override
  State<ShakeWidget> createState() => _ShakeWidgetState();
}

class _ShakeWidgetState extends State<ShakeWidget> with SingleTickerProviderStateMixin {
  late final AnimationController _animation;

  @override
  void initState() {
    super.initState();
    _animation = AnimationController(vsync: this, duration: widget.duration);
    widget.controller.addListener(_onShakeRequested);
  }

  @override
  void didUpdateWidget(covariant ShakeWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onShakeRequested);
      widget.controller.addListener(_onShakeRequested);
    }
    if (oldWidget.duration != widget.duration) {
      _animation.duration = widget.duration;
    }
  }

  void _onShakeRequested() {
    if (!mounted) return;
    _animation.forward(from: 0);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onShakeRequested);
    _animation.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _animation,
      child: widget.child,
      builder: (context, child) {
        final t = _animation.value;
        // Oscilação amortecida: forte no início e some no fim.
        final offset = math.sin(t * math.pi * 10) * widget.intensity * (1 - t);
        return Transform.translate(
          offset: Offset(offset, 0),
          child: child,
        );
      },
    );
  }
}
