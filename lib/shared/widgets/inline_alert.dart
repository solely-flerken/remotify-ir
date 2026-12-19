import 'package:material_ui/material_ui.dart';

class InlineAlert extends StatelessWidget {
  const InlineAlert(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      liveRegion: true,
      child: Text(
        text,
        style: theme.textTheme.labelMedium!.copyWith(
          color: theme.colorScheme.error,
        ),
      ),
    );
  }
}
