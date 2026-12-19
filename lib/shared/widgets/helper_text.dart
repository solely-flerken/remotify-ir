import 'package:material_ui/material_ui.dart';

class HelperText extends StatelessWidget {
  const HelperText(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodySmall!.copyWith(height: 1.5),
    );
  }
}
