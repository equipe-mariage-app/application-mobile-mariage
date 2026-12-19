import 'package:flutter/material.dart';

class SallioPrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;

  const SallioPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: FilledButton(
        onPressed: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Text(label, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
