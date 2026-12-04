import 'package:flutter/material.dart';

import '../theme/dosebell_tokens.dart';

class DosebellPrimaryButton extends StatelessWidget {
  const DosebellPrimaryButton({
    required this.label,
    required this.onPressed,
    this.minHeight = DosebellSizing.touchTarget,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: label,
      child: SizedBox(
        height: minHeight,
        width: double.infinity,
        child: FilledButton(onPressed: onPressed, child: Text(label)),
      ),
    );
  }
}
