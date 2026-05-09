import 'package:flutter/material.dart';
import 'package:momi/di/injection.dart';
import 'package:momi/domain/services/key_service.dart';
import 'package:momi/app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  final hasApiKey = await getIt<KeyService>().hasApiKey();

  runApp(MomIApp(hasApiKey: hasApiKey));
}
