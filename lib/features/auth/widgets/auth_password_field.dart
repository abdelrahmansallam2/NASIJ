import 'package:flutter/material.dart';

import '../registration/widgets/registration_field_style.dart';
import 'auth_password_visibility_toggle.dart';

class AuthPasswordField extends StatelessWidget {
  const AuthPasswordField({
    super.key,
    required this.fieldKey,
    required this.toggleKey,
    required this.controller,
    required this.focusNode,
    required this.scale,
    required this.hintText,
    required this.obscure,
    required this.toggleTooltip,
    required this.onToggle,
    required this.validator,
    required this.textInputAction,
    this.enabled = true,
    this.onChanged,
    this.onFieldSubmitted,
    this.textDirection,
    this.toggleColor,
  });

  final Key fieldKey;
  final Key toggleKey;
  final TextEditingController controller;
  final FocusNode focusNode;
  final double scale;
  final String hintText;
  final bool obscure;
  final String toggleTooltip;
  final VoidCallback onToggle;
  final FormFieldValidator<String> validator;
  final TextInputAction textInputAction;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onFieldSubmitted;
  final TextDirection? textDirection;
  final Color? toggleColor;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      key: fieldKey,
      controller: controller,
      focusNode: focusNode,
      obscureText: obscure,
      enabled: enabled,
      autofillHints: const [AutofillHints.newPassword],
      textInputAction: textInputAction,
      textDirection: textDirection,
      cursorColor: RegistrationFieldStyle.labelGreen,
      style: RegistrationFieldStyle.textStyle(
        s: scale,
        fill: RegistrationFieldStyle.background,
      ),
      decoration:
          RegistrationFieldStyle.decoration(
            s: scale,
            hintText: hintText,
            fill: RegistrationFieldStyle.background,
          ).copyWith(
            suffixIcon: AuthPasswordVisibilityToggle(
              key: toggleKey,
              scale: scale,
              obscure: obscure,
              tooltip: toggleTooltip,
              color: toggleColor,
              onPressed: onToggle,
            ),
            suffixIconConstraints: BoxConstraints.tight(
              Size(48 * scale, 48 * scale),
            ),
          ),
      onChanged: onChanged,
      onFieldSubmitted: onFieldSubmitted,
      validator: validator,
    );
  }
}
