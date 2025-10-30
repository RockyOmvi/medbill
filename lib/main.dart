import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';
import 'core/app.dart';
import 'core/services/db_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Initialize database (skip on web - will use IndexedDB/Firestore instead)
  if (!kIsWeb) {
    try {
      await DatabaseService.initialize();
    } catch (e) {
      debugPrint('Database initialization error: $e');
    }
  }
  
  // Initialize window manager for desktop only
  if (!kIsWeb && const bool.fromEnvironment('dart.library.io')) {
    try {
      await windowManager.ensureInitialized();
      await windowManager.setTitle('MedBill Manager');
      await windowManager.setMinimumSize(const Size(800, 600));
    } catch (e) {
      debugPrint('Window manager initialization error: $e');
    }
  }

  runApp(
    const ProviderScope(
      child: MedBillApp(),
    ),
  );
}
