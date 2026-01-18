import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import 'settings_provider.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _apiKeyController = TextEditingController();
  final _promptController = TextEditingController();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSettings();
  }

  Future<void> _loadSettings() async {
    final storage = ref.read(storageServiceProvider);
    final key = await storage.getApiKey();
    final prompt = await storage.getSystemPrompt();
    
    // Ensure app settings are loaded
    await ref.read(appSettingsProvider.notifier).loadSettings();

    setState(() {
      _apiKeyController.text = key ?? '';
      _promptController.text = prompt;
      _isLoading = false;
    });
  }


  Future<void> _save() async {
    final storage = ref.read(storageServiceProvider);
    await storage.saveApiKey(_apiKeyController.text.trim());
    await storage.saveSystemPrompt(_promptController.text.trim());
    if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Saved!')));
    }
  }

  Future<void> _resetPrompt() async {
      final storage = ref.read(storageServiceProvider);
      await storage.resetSystemPrompt();
      final prompt = await storage.getSystemPrompt(); // gets default
      setState(() {
          _promptController.text = prompt;
      });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('API Key', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _apiKeyController,
              obscureText: true,
              decoration: const InputDecoration(
                hintText: 'Enter your API Key',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 20),
            const Text('System Prompt', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _promptController,
              maxLines: 5,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                hintText: 'System prompt...',
              ),
            ),
            Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                    onPressed: _resetPrompt, 
                    child: const Text('Reset to Default')
                ),
            ),
            const SizedBox(height: 32),
            const Text('LLM Model', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 8),
            Consumer(builder: (context, ref, _) {
              final settings = ref.watch(appSettingsProvider);
              return Column(
                children: [
                  RadioListTile<String>(
                    title: const Text('Gemini 3 Flash Preview'),
                    value: 'gemini-3-flash-preview',
                    groupValue: settings.selectedModel,
                    onChanged: (value) {
                      if (value != null) {
                        ref.read(appSettingsProvider.notifier).setSelectedModel(value);
                      }
                    },
                  ),
                  RadioListTile<String>(
                    title: const Text('Gemini 2.5 Flash Lite'),
                    value: 'gemini-2.5-flash-lite',
                    groupValue: settings.selectedModel,
                    onChanged: (value) {
                      if (value != null) {
                        ref.read(appSettingsProvider.notifier).setSelectedModel(value);
                      }
                    },
                  ),
                ],
              );
            }),
            const SizedBox(height: 20),
            const Text('Appearance', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
            const SizedBox(height: 16),
            
            // Theme Mode Selector
            const Text('Theme Mode', style: TextStyle(fontWeight: FontWeight.w600)),
            Consumer(builder: (context, ref, _) {
              final settings = ref.watch(appSettingsProvider);
              return SegmentedButton<ThemeMode>(
                segments: const [
                  ButtonSegment(value: ThemeMode.system, label: Text('System')),
                  ButtonSegment(value: ThemeMode.light, label: Text('Light')),
                  ButtonSegment(value: ThemeMode.dark, label: Text('Dark')),
                ],
                selected: {settings.themeMode},
                onSelectionChanged: (Set<ThemeMode> newSelection) {
                  ref.read(appSettingsProvider.notifier).setThemeMode(newSelection.first);
                },
              );
            }),
            
            const SizedBox(height: 20),

            // Text Scale Selector
            const Text('Text Size', style: TextStyle(fontWeight: FontWeight.w600)),
            Consumer(builder: (context, ref, _) {
               final settings = ref.watch(appSettingsProvider);
               return Column(
                 children: [
                   Slider(
                     value: settings.textScale,
                     min: 0.8,
                     max: 1.6,
                     divisions: 4,
                     label: '${(settings.textScale * 100).round()}%',
                     onChanged: (value) {
                       ref.read(appSettingsProvider.notifier).setTextScale(value);
                     },
                   ),
                   Text('Current Scale: ${(settings.textScale * 100).round()}%'),
                 ],
               );
            }),

            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _save,
              child: const Padding(
                padding: EdgeInsets.all(12.0),
                child: Text('Save Settings', style: TextStyle(fontSize: 16)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
