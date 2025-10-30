import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../shared/presentation/providers/settings_provider.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final currencySymbol = ref.watch(currencySymbolProvider);
    final apiKey = ref.watch(geminiApiKeyProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        children: [
          ListTile(
            title: const Text('Theme'),
            subtitle: Text(_getThemeText(themeMode)),
            leading: const Icon(Icons.brightness_6),
            onTap: () => _showThemeDialog(context, ref, themeMode),
          ),
          ListTile(
            title: const Text('Currency Symbol'),
            subtitle: Text(currencySymbol),
            leading: const Icon(Icons.currency_rupee),
            onTap: () => _showCurrencyDialog(context, ref, currencySymbol),
          ),
          ListTile(
            title: const Text('Gemini API Key'),
            subtitle: Text(apiKey != null ? '••••${apiKey.substring(apiKey.length - 4)}' : 'Not set'),
            leading: const Icon(Icons.key),
            onTap: () => _showApiKeyDialog(context, ref, apiKey),
          ),
        ],
      ),
    );
  }

  String _getThemeText(ThemeMode mode) {
    switch (mode) {
      case ThemeMode.light:
        return 'Light';
      case ThemeMode.dark:
        return 'Dark';
      case ThemeMode.system:
        return 'System';
    }
  }

  Future<void> _showThemeDialog(BuildContext context, WidgetRef ref, ThemeMode currentTheme) async {
    final ThemeMode? result = await showDialog<ThemeMode>(
      context: context,
      builder: (context) => _ThemeSelectionDialog(currentTheme: currentTheme),
    );

    if (result != null) {
      await ref.read(themeModeProvider.notifier).setThemeMode(result);
    }
  }

  Future<void> _showCurrencyDialog(BuildContext context, WidgetRef ref, String currentSymbol) async {
    final controller = TextEditingController(text: currentSymbol);

    final bool? result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Currency Symbol'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Currency Symbol',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == true && controller.text.isNotEmpty) {
      await ref.read(currencySymbolProvider.notifier).setCurrencySymbol(controller.text);
    }
  }

  Future<void> _showApiKeyDialog(BuildContext context, WidgetRef ref, String? currentKey) async {
    final controller = TextEditingController(text: currentKey);

    final bool? result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Set Gemini API Key'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: controller,
              decoration: const InputDecoration(
                labelText: 'API Key',
              ),
              obscureText: true,
            ),
            const SizedBox(height: 8),
            const Text(
              'Get your API key from Google AI Studio',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result == true && controller.text.isNotEmpty) {
      await ref.read(geminiApiKeyProvider.notifier).setApiKey(controller.text);
    }
  }
}

class _ThemeSelectionDialog extends StatefulWidget {
  final ThemeMode currentTheme;

  const _ThemeSelectionDialog({required this.currentTheme});

  @override
  State<_ThemeSelectionDialog> createState() => _ThemeSelectionDialogState();
}

class _ThemeSelectionDialogState extends State<_ThemeSelectionDialog> {
  late ThemeMode selectedTheme;

  @override
  void initState() {
    super.initState();
    selectedTheme = widget.currentTheme;
  }

  @override
  Widget build(BuildContext context) {
    return SimpleDialog(
      title: const Text('Choose Theme'),
      children: [
        _ThemeOption(
          title: 'System',
          value: ThemeMode.system,
          selectedValue: selectedTheme,
          onTap: () => Navigator.pop(context, ThemeMode.system),
        ),
        _ThemeOption(
          title: 'Light',
          value: ThemeMode.light,
          selectedValue: selectedTheme,
          onTap: () => Navigator.pop(context, ThemeMode.light),
        ),
        _ThemeOption(
          title: 'Dark',
          value: ThemeMode.dark,
          selectedValue: selectedTheme,
          onTap: () => Navigator.pop(context, ThemeMode.dark),
        ),
      ],
    );
  }
}

class _ThemeOption extends StatelessWidget {
  final String title;
  final ThemeMode value;
  final ThemeMode selectedValue;
  final VoidCallback onTap;

  const _ThemeOption({
    required this.title,
    required this.value,
    required this.selectedValue,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isSelected = value == selectedValue;
    return ListTile(
      title: Text(title),
      leading: Container(
        width: 20,
        height: 20,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: isSelected ? Theme.of(context).primaryColor : Colors.grey,
            width: 2,
          ),
        ),
        child: isSelected
            ? Center(
                child: Container(
                  width: 10,
                  height: 10,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Theme.of(context).primaryColor,
                  ),
                ),
              )
            : null,
      ),
      onTap: onTap,
    );
  }
}