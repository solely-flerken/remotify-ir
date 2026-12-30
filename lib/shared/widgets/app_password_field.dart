import 'package:material_ui/material_ui.dart';
import 'package:remotify_ir/shared/widgets/app_text_field.dart';

/// An [AppTextField] that hides its text, with an eye button to reveal it.
class AppPasswordField extends AppTextField {
  const AppPasswordField({
    super.key,
    required this.showTooltip,
    required this.hideTooltip,
    super.controller,
    super.hintText,
    super.style,
    super.onChanged,
    super.onSubmitted,
    super.readOnly,
    super.autofocus,
  }) : super(
         keyboardType: TextInputType.visiblePassword,
         autocorrect: false,
         enableSuggestions: false,
       );

  final String showTooltip;
  final String hideTooltip;

  @override
  State<AppTextField> createState() => _AppPasswordFieldState();
}

class _AppPasswordFieldState extends AppTextFieldState<AppPasswordField> {
  bool _obscured = true;

  @override
  bool get obscureText => _obscured;

  @override
  Widget buildSuffix(BuildContext context) {
    return IconButton(
      style: IconButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
        padding: EdgeInsets.zero,
        minimumSize: const Size.square(AppTextField.suffixExtent),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      iconSize: 20,
      icon: Icon(
        _obscured ? Icons.visibility_outlined : Icons.visibility_off_outlined,
      ),
      tooltip: _obscured ? widget.showTooltip : widget.hideTooltip,
      onPressed: () => setState(() => _obscured = !_obscured),
    );
  }
}
