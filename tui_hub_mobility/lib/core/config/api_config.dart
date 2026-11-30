import 'package:flutter/foundation.dart';

Uri get apiBaseUrl {
  const override = String.fromEnvironment('API_BASE_URL');
  final host = !kIsWeb && defaultTargetPlatform == TargetPlatform.android
      ? '10.0.2.2'
      : 'localhost';
  return Uri.parse(override.isEmpty ? 'http://$host:8000' : override);
}
