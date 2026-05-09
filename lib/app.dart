import 'package:flutter/material.dart';
import 'package:momi/core/theme/app_theme.dart';
import 'package:momi/router/app_router.dart';

class MomIApp extends StatelessWidget {
  const MomIApp({super.key, required this.hasApiKey});

  final bool hasApiKey;

  @override
  Widget build(BuildContext context) {
    final router = AppRouter.create(hasApiKey: hasApiKey);

    return MaterialApp.router(
      title: '魔米',
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.system,
      routerConfig: router,
    );
  }
}
