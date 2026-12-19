import 'package:material_ui/material_ui.dart';

class AppHeader extends StatelessWidget {
  const AppHeader({
    super.key,
    required this.title,
    this.leading,
    this.actions = const [],
    this.showSeparator = true,
    this.bottom,
  });

  final String title;
  final Widget? leading;
  final List<Widget> actions;
  final bool showSeparator;

  /// Replaces the separator when set.
  final Widget? bottom;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 64,
          child: Padding(
            padding: EdgeInsetsDirectional.only(
              start: leading == null ? 24 : 12,
              end: actions.isEmpty ? 24 : 12,
            ),
            child: Row(
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 4)],
                Expanded(
                  child: Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                ...actions,
              ],
            ),
          ),
        ),
        ?(bottom ?? (showSeparator ? const HeaderSeparator() : null)),
      ],
    );
  }
}

/// Short rule under a header; its length is 20% of the screen width.
class HeaderSeparator extends StatelessWidget {
  const HeaderSeparator({super.key});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final width = MediaQuery.sizeOf(context).width * 0.2;
    return Padding(
      padding: const EdgeInsetsDirectional.only(start: 24),
      child: Align(
        alignment: AlignmentDirectional.centerStart,
        child: SizedBox(
          width: width,
          height: 1,
          child: ColoredBox(color: cs.onSurface.withValues(alpha: 0.4)),
        ),
      ),
    );
  }
}
