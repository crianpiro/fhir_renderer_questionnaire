import 'package:flutter/material.dart';

enum StatusTone {
  info(Icons.info_outline, Color(0xFF0F5C6E), Color(0xFFEAF4F7)),
  success(Icons.check_circle_outline, Color(0xFF1B6B45), Color(0xFFE8F5EE)),
  warning(Icons.warning_amber_rounded, Color(0xFF8A4B08), Color(0xFFFDF3E3));

  const StatusTone(this.icon, this.foreground, this.background);

  final IconData icon;
  final Color foreground;
  final Color background;
}

/// Inline message with an icon, tinted according to its [tone].
class StatusBanner extends StatelessWidget {
  const StatusBanner({
    super.key,
    required this.tone,
    required this.message,
    this.title,
  });

  final StatusTone tone;
  final String? title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: tone.background,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: tone.foreground.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(tone.icon, color: tone.foreground, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (title != null)
                  Text(
                    title!,
                    style: TextStyle(
                      color: tone.foreground,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                Text(
                  message,
                  style: TextStyle(color: tone.foreground, height: 1.4),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
