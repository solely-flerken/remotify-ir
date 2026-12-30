import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/core/theme/app_mono_text_theme.dart';

/// A framed block in Settings that says what the AI features use right now.
class UsageCard extends StatelessWidget {
  const UsageCard({super.key, required this.label, required this.children});

  final String label;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(
          color: cs.onSurface.withValues(alpha: 0.25),
          width: 1.5,
        ),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: MonoTextTheme.of(context).caps
                .copyWith(color: cs.onSurfaceVariant),
          ),
          const SizedBox(height: 8),
          ...children,
        ],
      ),
    );
  }
}
