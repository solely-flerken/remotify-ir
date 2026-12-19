import 'package:material_ui/material_ui.dart';

class MonoTextTheme extends ThemeExtension<MonoTextTheme> {
  const MonoTextTheme({required this.body, required this.strong});

  factory MonoTextTheme.from(ColorScheme cs) {
    final base = TextStyle(
      fontFamily: 'GeistMono',
      fontSize: 13,
      fontWeight: FontWeight.w400,
      color: cs.onSurface,
    );
    return MonoTextTheme(
      body: base,
      strong: base.copyWith(fontWeight: FontWeight.w500),
    );
  }

  final TextStyle body;
  final TextStyle strong;

  static MonoTextTheme of(BuildContext context) =>
      Theme.of(context).extension<MonoTextTheme>()!;

  @override
  MonoTextTheme copyWith({TextStyle? body, TextStyle? strong}) =>
      MonoTextTheme(body: body ?? this.body, strong: strong ?? this.strong);

  @override
  MonoTextTheme lerp(ThemeExtension<MonoTextTheme>? other, double t) {
    if (other is! MonoTextTheme) return this;
    return MonoTextTheme(
      body: TextStyle.lerp(body, other.body, t)!,
      strong: TextStyle.lerp(strong, other.strong, t)!,
    );
  }
}
