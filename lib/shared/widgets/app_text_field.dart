import 'package:material_ui/material_ui.dart';

/// The app's underlined text input. Extend it, and [AppTextFieldState], for
/// inputs that add behaviour; the look stays here.
class AppTextField extends StatefulWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.hintText,
    this.style,
    this.onChanged,
    this.onSubmitted,
    this.readOnly = false,
    this.enabled,
    this.autofocus = false,
    this.maxLength,
    this.minLines,
    this.maxLines = 1,
    this.textCapitalization = TextCapitalization.none,
    this.keyboardType,
    this.autocorrect = true,
    this.enableSuggestions = true,
    this.contentPadding = const EdgeInsets.symmetric(vertical: verticalPadding),
  });

  /// Space between the text and the underline. Enough that a single line is at
  /// least as high as [suffixExtent], so a suffix never makes a field taller.
  static const double verticalPadding = 12;

  /// Width and height of the suffix slot.
  static const double suffixExtent = 40;

  final TextEditingController? controller;
  final String? hintText;
  final TextStyle? style;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool readOnly;
  final bool? enabled;
  final bool autofocus;
  final int? maxLength;
  final int? minLines;
  final int? maxLines;
  final TextCapitalization textCapitalization;
  final TextInputType? keyboardType;
  final bool autocorrect;
  final bool enableSuggestions;

  /// Only for a field whose place in the layout leaves no room above the text.
  final EdgeInsetsGeometry contentPadding;

  @override
  State<AppTextField> createState() => AppTextFieldState<AppTextField>();
}

class AppTextFieldState<T extends AppTextField> extends State<T> {
  /// Whether the text is hidden.
  @protected
  bool get obscureText => false;

  /// Trailing control, laid out in the suffix slot.
  @protected
  Widget? buildSuffix(BuildContext context) => null;

  @override
  Widget build(BuildContext context) {
    final suffix = buildSuffix(context);
    return TextField(
      controller: widget.controller,
      style: widget.style,
      onChanged: widget.onChanged,
      onSubmitted: widget.onSubmitted,
      readOnly: widget.readOnly,
      enabled: widget.enabled,
      autofocus: widget.autofocus,
      maxLength: widget.maxLength,
      minLines: widget.minLines,
      maxLines: widget.maxLines,
      textCapitalization: widget.textCapitalization,
      keyboardType: widget.keyboardType,
      autocorrect: widget.autocorrect,
      enableSuggestions: widget.enableSuggestions,
      obscureText: obscureText,
      textAlignVertical: TextAlignVertical.center,
      decoration: InputDecoration(
        hintText: widget.hintText,
        contentPadding: widget.contentPadding,
        suffixIcon: suffix,
        suffixIconConstraints: const BoxConstraints.tightFor(
          width: AppTextField.suffixExtent,
          height: AppTextField.suffixExtent,
        ),
      ),
    );
  }
}
