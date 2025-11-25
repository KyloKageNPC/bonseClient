import 'package:flutter/material.dart';

/// Animated typing indicator showing someone is typing
class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
          child: Icon(
            Icons.local_hospital,
            size: 18,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey[200],
            borderRadius: BorderRadius.circular(18),
          ),
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildDot(0, _controller.value),
                  const SizedBox(width: 4),
                  _buildDot(1, _controller.value),
                  const SizedBox(width: 4),
                  _buildDot(2, _controller.value),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDot(int index, double animationValue) {
    // Offset animation so dots animate in sequence
    final dotValue = ((animationValue - (index * 0.2)) % 1.0);
    final opacity = (dotValue < 0.5) ? dotValue * 2 : (1.0 - dotValue) * 2;

    return Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: Colors.grey[600]!.withValues(alpha: opacity.clamp(0.3, 1.0)),
        shape: BoxShape.circle,
      ),
    );
  }
}
