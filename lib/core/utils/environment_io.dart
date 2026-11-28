import 'dart:io';

/// True inside `flutter test`, where platform plugins are not registered.
bool get isFlutterTest => Platform.environment.containsKey('FLUTTER_TEST');
