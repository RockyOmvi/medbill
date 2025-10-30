import 'package:flutter/material.dart';

/// Utility class for safe BuildContext operations across async gaps
class ContextUtils {
  /// Safely execute a function with BuildContext after async operations
  static void safeExecute(
    BuildContext context, 
    bool mounted, 
    VoidCallback callback
  ) {
    if (mounted && context.mounted) {
      callback();
    }
  }

  /// Safely navigate after async operations
  static void safeNavigate(
    BuildContext context,
    bool mounted,
    VoidCallback navigationCallback,
  ) {
    if (mounted && context.mounted) {
      navigationCallback();
    }
  }

  /// Safely show snackbar after async operations
  static void safeShowSnackBar(
    BuildContext context,
    bool mounted,
    SnackBar snackBar,
  ) {
    if (mounted && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(snackBar);
    }
  }
}
