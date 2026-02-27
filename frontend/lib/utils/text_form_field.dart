import 'package:flutter/material.dart';

Widget responsiveFieldWrapper({
  required Widget child,
  required Size size,
}) {
  const double maxWidth = 500;

  if (size.width > 600) {
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: maxWidth,
        ),
        child: child,
      ),
    );
  }

  return child;
}
