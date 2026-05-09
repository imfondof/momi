import 'package:flutter/material.dart';
import 'package:momi/core/constants/model_constants.dart';
import 'package:momi/di/injection.dart';
import 'package:momi/data/repositories/settings_repository.dart';
import 'package:momi/domain/enums/api_format.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _settings = getIt<SettingsRepository>();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('设置')),
      body: ListView(
        children: [
          // Theme
          _SectionTitle(title: '外观'),
          ListTile(
            leading: const Icon(Icons.palette),
            title: const Text('主题模式'),
            subtitle: Text(_settings.getThemeMode()),
            onTap: () => _showThemeDialog(),
          ),

          const Divider(),

          // Model
          _SectionTitle(title: '模型'),
          ListTile(
            leading: const Icon(Icons.smart_toy),
            title: const Text('默认模型'),
            subtitle: Text(_settings.getSelectedModel().displayName),
            onTap: () => _showModelDialog(),
          ),
          SwitchListTile(
            secondary: const Icon(Icons.psychology),
            title: const Text('默认开启思考'),
            value: _settings.getThinkingEnabled(),
            onChanged: (value) {
              _settings.setThinkingEnabled(value);
              setState(() {});
            },
          ),

          const Divider(),

          // API
          _SectionTitle(title: 'API'),
          ListTile(
            leading: const Icon(Icons.api),
            title: const Text('API 格式'),
            subtitle: Text(_settings.getApiFormat().displayName),
            onTap: () => _showApiFormatDialog(),
          ),
          ListTile(
            leading: const Icon(Icons.key),
            title: const Text('API Key'),
            subtitle: const Text('已配置'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () {
              // TODO: Navigate to key management
            },
          ),
        ],
      ),
    );
  }

  void _showThemeDialog() {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('主题模式'),
        children: ['light', 'dark', 'system'].map((mode) {
          return SimpleDialogOption(
            onPressed: () {
              _settings.setThemeMode(mode);
              Navigator.pop(context);
              setState(() {});
            },
            child: Text(mode == 'light' ? '浅色' : mode == 'dark' ? '深色' : '跟随系统'),
          );
        }).toList(),
      ),
    );
  }

  void _showModelDialog() {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('默认模型'),
        children: MimoModelId.values.where((m) => !m.isTts).map((model) {
          return SimpleDialogOption(
            onPressed: () {
              _settings.setSelectedModel(model);
              Navigator.pop(context);
              setState(() {});
            },
            child: Text(model.displayName),
          );
        }).toList(),
      ),
    );
  }

  void _showApiFormatDialog() {
    showDialog(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('API 格式'),
        children: ApiFormat.values.map((format) {
          return SimpleDialogOption(
            onPressed: () {
              _settings.setApiFormat(format);
              Navigator.pop(context);
              setState(() {});
            },
            child: Text(format.displayName),
          );
        }).toList(),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Text(
        title,
        style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: Theme.of(context).colorScheme.primary,
            ),
      ),
    );
  }
}
