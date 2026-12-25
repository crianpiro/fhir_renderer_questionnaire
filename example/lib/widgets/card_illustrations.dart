import 'package:example/theme/app_theme.dart';
import 'package:flutter/material.dart';

/// Decorative area at the top of a card.
class CardIllustration extends StatelessWidget {
  const CardIllustration({
    super.key,
    required this.accent,
    required this.child,
  });

  final Accent accent;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ExcludeSemantics(
      child: IgnorePointer(
        child: ExcludeFocus(
          child: Container(
            height: 128,
            color: accent.background,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: FittedBox(
              fit: BoxFit.scaleDown,
              child: Theme(
                data: theme.copyWith(
                  colorScheme: theme.colorScheme.copyWith(
                    primary: accent.foreground,
                  ),
                ),
                child: child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// White surface that stands for a control or a sheet.
class _Paper extends StatelessWidget {
  const _Paper({required this.width, required this.child});

  final double width;
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(12),
      boxShadow: const [
        BoxShadow(
          color: Color(0x141D2B36),
          blurRadius: 12,
          offset: Offset(0, 4),
        ),
      ],
    ),
    child: child,
  );
}

/// Bar that stands for a line of text or a control.
class _Bar extends StatelessWidget {
  const _Bar({this.width, this.height = 8, this.color});

  final double? width;
  final double height;
  final Color? color;

  @override
  Widget build(BuildContext context) => Container(
    width: width,
    height: height,
    decoration: BoxDecoration(
      color: color ?? const Color(0xFFE9E5DD),
      borderRadius: BorderRadius.circular(height / 2),
    ),
  );
}

class ListIllustration extends StatelessWidget {
  const ListIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Column(
      spacing: 8,
      children: [
        for (final width in const [70.0, 100.0])
          _Paper(
            width: 200,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [_Bar(width: width, color: color), const _Bar()],
            ),
          ),
      ],
    );
  }
}

class PagesIllustration extends StatelessWidget {
  const PagesIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Column(
      spacing: 10,
      children: [
        Row(
          spacing: 10,
          children: [
            Icon(Icons.chevron_left_rounded, color: color),
            _Paper(
              width: 130,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 7,
                children: [
                  _Bar(width: 70, color: color),
                  const _Bar(),
                  const _Bar(width: 80),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: color),
          ],
        ),
        Row(
          spacing: 6,
          children: [
            _Bar(width: 22, color: color),
            const _Bar(width: 8, color: Colors.white),
            const _Bar(width: 8, color: Colors.white),
          ],
        ),
      ],
    );
  }
}

class SliversIllustration extends StatelessWidget {
  const SliversIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return _Paper(
      width: 200,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 7,
        children: [
          _Bar(height: 18, color: color),
          const _Bar(width: 120),
          const _Bar(),
          _Bar(height: 18, color: color.withValues(alpha: 0.35)),
        ],
      ),
    );
  }
}

class ChoiceIllustration extends StatelessWidget {
  const ChoiceIllustration({super.key});

  @override
  Widget build(BuildContext context) => SegmentedButton<int>(
    segments: const [
      ButtonSegment(value: 0, label: Text('Great')),
      ButtonSegment(value: 1, label: Text('Okay')),
      ButtonSegment(value: 2, label: Text('Unwell')),
    ],
    selected: const {0},
    onSelectionChanged: (_) {},
  );
}

class BooleanIllustration extends StatelessWidget {
  const BooleanIllustration({super.key});

  @override
  Widget build(BuildContext context) => _Paper(
    width: 220,
    child: Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text('Do you smoke?'),
        Switch(value: true, onChanged: (_) {}),
      ],
    ),
  );
}

class FieldIllustration extends StatelessWidget {
  const FieldIllustration({super.key});

  @override
  Widget build(BuildContext context) => const _ControlIllustration(
    label: 'First name',
    value: 'Ada',
    icon: Icons.edit_outlined,
  );
}

class DateIllustration extends StatelessWidget {
  const DateIllustration({super.key});

  @override
  Widget build(BuildContext context) => const _ControlIllustration(
    label: 'Your visit',
    value: 'Mar 14, 2:30 PM',
    icon: Icons.calendar_today_outlined,
  );
}

class ReferenceIllustration extends StatelessWidget {
  const ReferenceIllustration({super.key});

  @override
  Widget build(BuildContext context) => const _ControlIllustration(
    label: 'Your doctor',
    value: 'Dr. Sarah Johnson',
    icon: Icons.search,
  );
}

class _ControlIllustration extends StatelessWidget {
  const _ControlIllustration({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return _Paper(
      width: 220,
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(fontSize: 12, color: color)),
                Text(
                  value,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Icon(icon, size: 20, color: color),
        ],
      ),
    );
  }
}

class GroupIllustration extends StatelessWidget {
  const GroupIllustration({super.key});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return _Paper(
      width: 220,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 8,
        children: [
          Row(
            spacing: 8,
            children: [
              Icon(Icons.folder_outlined, size: 20, color: color),
              const Expanded(
                child: Text(
                  'About you',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ),
              Icon(Icons.expand_less, size: 20, color: color),
            ],
          ),
          const _Bar(),
          const _Bar(width: 120),
        ],
      ),
    );
  }
}

class DisplayIllustration extends StatelessWidget {
  const DisplayIllustration({super.key});

  @override
  Widget build(BuildContext context) => _Paper(
    width: 220,
    child: Row(
      spacing: 10,
      children: [
        Icon(
          Icons.tips_and_updates_outlined,
          color: Theme.of(context).colorScheme.primary,
        ),
        const Expanded(child: Text('This takes about two minutes.')),
      ],
    ),
  );
}
