
import 'package:flutter/material.dart';


class CommonButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool elevated;
  final Widget? leading;

  const CommonButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.elevated = true,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {
    final child = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (leading != null) ...[
          leading!,
          const SizedBox(width: 8),
        ],
        Text(label, style: Theme.of(context).textTheme.labelLarge),
      ],
    );

    if (elevated) {
      return ElevatedButton(
        onPressed: onPressed,
        child: child,
      );
    }

    return TextButton(onPressed: onPressed, child: child);
  }
}
