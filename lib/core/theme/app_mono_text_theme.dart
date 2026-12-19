import 'package:material_ui/material_ui.dart';

class MonoTextTheme extends ThemeExtension<MonoTextTheme> {
  const MonoTextTheme({
    required this.body,
    required this.strong,
    required this.caps,
    required this.small,
  });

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
      caps: base.copyWith(fontSize: 10, letterSpacing: 0.8),
      small: base.copyWith(fontSize: 11),
    );
  }

  final TextStyle body;
  final TextStyle strong;
  final TextStyle caps;
  final TextStyle small;

  static MonoTextTheme of(BuildContext context) =>
      Theme.of(context).extension<MonoTextTheme>()!;

  @override
  MonoTextTheme copyWith({
    TextStyle? body,
    TextStyle? strong,
    TextStyle? caps,
    TextStyle? small,
  }) => MonoTextTheme(
    body: body ?? this.body,
    strong: strong ?? this.strong,
    caps: caps ?? this.caps,
    small: small ?? this.small,
  );

  @override
  MonoTextTheme lerp(ThemeExtension<MonoTextTheme>? other, double t) {
    if (other is! MonoTextTheme) return this;
    return MonoTextTheme(
      body: TextStyle.lerp(body, other.body, t)!,
      strong: TextStyle.lerp(strong, other.strong, t)!,
      caps: TextStyle.lerp(caps, other.caps, t)!,
      small: TextStyle.lerp(small, other.small, t)!,
    );
  }
}
