import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../controllers/auth_controller.dart';

final authProvider = ChangeNotifierProvider<AuthController>((ref) {
  const configured = String.fromEnvironment('API_BASE_URL');
  final host = defaultTargetPlatform == TargetPlatform.android ? '10.0.2.2' : '127.0.0.1';
  final base = configured.isEmpty ? 'http://$host:8000/api' : configured;
  return AuthController(Dio(BaseOptions(
    baseUrl: base.endsWith('/') ? base : '$base/',
    headers: {'Accept': 'application/json'},
    connectTimeout: const Duration(seconds: 12),
    receiveTimeout: const Duration(seconds: 20),
  )));
});
