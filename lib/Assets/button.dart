// lib/Assets/button.dart
import 'package:flutter/material.dart';

Widget buttonPrimaryRounded(
  BuildContext context,
  String text,
  VoidCallback action,
  double largo,
) {
  return SizedBox(
    width: largo * MediaQuery.of(context).size.width * 0.01,
    height: 50,
    child: ElevatedButton(
      style: ButtonStyle(
        shape: WidgetStateProperty.all<RoundedRectangleBorder>(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10.0)),
        ),
      ),
      onPressed: () async {
        action();
      },
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 20.0,
          fontWeight: FontWeight.bold,
          fontStyle: FontStyle.italic,
        ),
      ),
    ),
  );
}
