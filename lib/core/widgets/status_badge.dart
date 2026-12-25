import 'package:flutter/widgets.dart';

import '../theme/app_colors.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color? color;

  const StatusBadge({super.key, required this.label, this.color});

  Color _resolveColor() {
    if (color != null) return color!;
    final lower = label.toLowerCase();
    if (lower.contains('on time') ||
        lower.contains('active') ||
        lower.contains('confirmed') ||
        lower.contains('resolved') ||
        lower.contains('completed') ||
        lower.contains('delivered') ||
        lower.contains('processed') ||
        lower.contains('boarded') ||
        lower.contains('low')) {
      return AppColors.success;
    }
    if (lower.contains('delay') ||
        lower.contains('progress') ||
        lower.contains('pending') ||
        lower.contains('moderate') ||
        lower.contains('scheduled') ||
        lower.contains('en route')) {
      return AppColors.warning;
    }
    if (lower.contains('cancel') ||
        lower.contains('divert') ||
        lower.contains('severe') ||
        lower.contains('high') ||
        lower.contains('failed') ||
        lower.contains('open')) {
      return AppColors.danger;
    }
    return AppColors.cobalt;
  }

  @override
  Widget build(BuildContext context) {
    final tone = _resolveColor();
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4.5),
      decoration: BoxDecoration(
        color: tone.op(0.13),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: tone.op(0.28), width: 1),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(color: tone, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              color: tone,
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
