import 'package:flutter/foundation.dart';

class ApiConfig {
  static String get baseUrl {
    if (kIsWeb) {
      return 'http://localhost:8000';
    }
    return 'http://192.168.1.101:8000';
  }

  static String get entries => '$baseUrl/entries';
  static String get parties => '$baseUrl/parties';
  static String get assets => '$baseUrl/assets';
  static String get sites => '$baseUrl/sites';
  static String get labour => '$baseUrl/api/labour';
  static String get reports => '$baseUrl/reports';
  static String get aiQuery => '$baseUrl/ai/query';
}
