import 'dart:io';

/// Script to patch Windows plugin files to exclude flutter_secure_storage_windows
/// This is needed because the plugin requires ATL/MFC which is not available in VS Build Tools
void main() {
  stdout.writeln('Patching Windows plugin files...');
  
  // Patch generated_plugins.cmake
  final cmakeFile = File('windows/flutter/generated_plugins.cmake');
  if (cmakeFile.existsSync()) {
    var content = cmakeFile.readAsStringSync();
    content = content.replaceAll(
      '  flutter_secure_storage_windows\n',
      '  # flutter_secure_storage_windows # Excluded - requires ATL/MFC\n',
    );
    cmakeFile.writeAsStringSync(content);
    stdout.writeln('✓ Patched generated_plugins.cmake');
  }
  
  // Patch generated_plugin_registrant.cc
  final registrantFile = File('windows/flutter/generated_plugin_registrant.cc');
  if (registrantFile.existsSync()) {
    var content = registrantFile.readAsStringSync();
    
    // Comment out the include
    content = content.replaceAll(
      '#include <flutter_secure_storage_windows/flutter_secure_storage_windows_plugin.h>',
      '// #include <flutter_secure_storage_windows/flutter_secure_storage_windows_plugin.h>',
    );
    
    // Comment out the registration
    content = content.replaceAll(
      RegExp(r'  FlutterSecureStorageWindowsPluginRegisterWithRegistrar\(\s*registry->GetRegistrarForPlugin\("FlutterSecureStorageWindowsPlugin"\)\);'),
      '  // FlutterSecureStorageWindowsPluginRegisterWithRegistrar(\n  //     registry->GetRegistrarForPlugin("FlutterSecureStorageWindowsPlugin"));',
    );
    
    registrantFile.writeAsStringSync(content);
    stdout.writeln('✓ Patched generated_plugin_registrant.cc');
  }
  
  stdout.writeln('Windows plugin files patched successfully!');
  stdout.writeln('Note: Using SecureStorageService with SharedPreferences on Windows instead.');
}
