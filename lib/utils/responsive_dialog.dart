import 'package:flutter/material.dart';

Future<T?> showResponsiveDialog<T>({
  required BuildContext context,
  required Widget child,
  String? title,
  double? width,
  double? height,
  bool barrierDismissible = true,
}) {
  return showDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    builder: (context) {
      return LayoutBuilder(
        builder: (context, constraints) {
          final isWideScreen = constraints.maxWidth >= 600;
          final dialogWidth = isWideScreen
              ? (width ?? 500).clamp(300.0, 600.0)
              : constraints.maxWidth * 0.9;
          final dialogHeight = isWideScreen
              ? (height ?? 400).clamp(200.0, 500.0)
              : constraints.maxHeight * 0.8;

          return Dialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            child: Container(
              width: dialogWidth,
              constraints: BoxConstraints(maxHeight: dialogHeight),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (title != null)
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          colors: [Color(0xFFFFB6C1), Color(0xFFFF69B4)],
                        ),
                        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                      ),
                      child: Row(
                        children: [
                          Expanded(child: Text(title, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white))),
                          if (barrierDismissible)
                            IconButton(
                              icon: const Icon(Icons.close, color: Colors.white),
                              onPressed: () => Navigator.pop(context),
                            ),
                        ],
                      ),
                    ),
                  Flexible(child: child),
                ],
              ),
            ),
          );
        },
      );
    },
  );
}
