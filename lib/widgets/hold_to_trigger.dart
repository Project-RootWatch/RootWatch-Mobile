import 'package:flutter/material.dart';
import '../theme.dart';

class HoldToTrigger extends StatefulWidget {
  final Future<void> Function() onComplete;
  final bool disabled;

  const HoldToTrigger({super.key, required this.onComplete, this.disabled = false});

  @override
  State<HoldToTrigger> createState() => _HoldToTriggerState();
}

class _HoldToTriggerState extends State<HoldToTrigger> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: const Duration(seconds: 3));
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) _complete();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _start() {
    if (widget.disabled || _busy) return;
    _controller.forward(from: 0);
  }

  void _cancel() {
    if (_busy) return;
    if (_controller.status != AnimationStatus.completed) _controller.reverse();
  }

  Future<void> _complete() async {
    setState(() => _busy = true);
    await widget.onComplete();
    _controller.value = 0;
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTapDown: (_) => _start(),
          onTapUp: (_) => _cancel(),
          onTapCancel: _cancel,
          child: SizedBox(
            width: 76,
            height: 76,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Container(
                  decoration: BoxDecoration(
                    color: AppColors.surface2,
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.border),
                  ),
                ),
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, _) => CustomPaint(
                    size: const Size(76, 76),
                    painter: _RingPainter(progress: _controller.value),
                  ),
                ),
                Icon(Icons.water_drop_outlined, color: widget.disabled ? AppColors.textMuted : AppColors.accent),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(_busy ? 'SENDING...' : 'HOLD', style: AppFonts.mono(color: AppColors.textMuted)),
      ],
    );
  }
}

class _RingPainter extends CustomPainter {
  final double progress;
  _RingPainter({required this.progress});

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(2, 2, size.width - 4, size.height - 4);
    final paint = Paint()
      ..color = AppColors.accent
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, -1.5708, 6.2832 * progress, false, paint);
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) => oldDelegate.progress != progress;
}
