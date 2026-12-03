import 'package:flutter/material.dart';

import '../registration/widgets/registration_field_style.dart';

class AuthPasswordVisibilityToggle extends StatelessWidget {
  const AuthPasswordVisibilityToggle({
    super.key,
    required this.scale,
    required this.obscure,
    required this.onPressed,
    required this.tooltip,
    this.color,
  });

  final double scale;
  final bool obscure;
  final VoidCallback onPressed;
  final String tooltip;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 48 * scale,
      height: 48 * scale,
      child: IconButton(
        onPressed: onPressed,
        tooltip: tooltip,
        padding: EdgeInsets.zero,
        constraints: BoxConstraints.tight(Size(48 * scale, 48 * scale)),
        icon: Icon(
          obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined,
          size: 24 * scale,
          color: color ?? RegistrationFieldStyle.hint,
        ),
      ),
    );
  }
}
