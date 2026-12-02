import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import '../models/staff_user.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._api);
  final Dio _api;
  StaffUser? user;
  String? _token;

  Future<void> login(String email, String password) =>
      _start('login', {'email': email.trim(), 'password': password});

  Future<void> signup(String name, String email, String password, String confirmation) =>
      _start('register', {'name': name.trim(), 'email': email.trim(),
        'password': password, 'password_confirmation': confirmation});

  Future<void> _start(String path, Map<String, String> input) async {
    final response = await _api.post<Map<String, dynamic>>(path, data: input);
    final data = response.data!;
    final profile = StaffUser.fromJson(data['user'] as Map<String, dynamic>);
    _token = data['token'] as String;
    user = profile;
    notifyListeners();
  }

  Future<Response<dynamic>> _request(String path, {String method = 'GET', Map<String, dynamic>? data}) async {
    final token = _token;
    try {
      return await _api.request<dynamic>(path, data: data, options: Options(method: method,
        headers: {'Authorization': 'Bearer $token'}));
    } on DioException catch (error) {
      if (error.response?.statusCode == 401 && _token == token) _clear();
      rethrow;
    }
  }

  Future<Map<String,dynamic>> registry() async =>
      (await _request('registry')).data as Map<String,dynamic>;

  Future<dynamic> save(String path, Map<String,dynamic> data) async =>
      (await _request(path, method: 'POST', data: data)).data;

  Future<void> refreshProfile() async {
    final token = _token;
    final response = await _request('me');
    if (token != _token) return;
    user = StaffUser.fromJson(response.data as Map<String, dynamic>);
    notifyListeners();
  }

  Future<String> station() async =>
      (await _request('workspace')).data['station'] as String;

  Future<List<StaffUser>> pendingOfficers() async {
    final rows = (await _request('officers/pending')).data as List;
    return rows.map((row) => StaffUser.fromJson(row as Map<String, dynamic>)).toList();
  }

  Future<void> approve(int id) async {
    await _request('officers/$id/approve', method: 'POST');
  }

  Future<void> logout() async {
    await _request('logout', method: 'POST');
    _clear();
  }

  void _clear() {
    _token = null;
    user = null;
    notifyListeners();
  }

  @override
  void dispose() {
    _api.close(force: true);
    super.dispose();
  }
}

String apiMessage(Object error) {
  if (error is DioException) {
    final response = error.response;
    if (response == null) return 'Could not reach the RMS server. Check the connection and try again.';
    final data = response.data;
    if (response.statusCode == 422 && data is Map && data['errors'] is Map) {
      return (data['errors'] as Map).values.whereType<List>().expand((e) => e).join('\n');
    }
    if (response.statusCode == 429) return 'Too many attempts. Try again in a minute.';
    if ((response.statusCode ?? 500) < 500 && data is Map && data['message'] is String) {
      return data['message'] as String;
    }
  }
  return 'The RMS server returned an unexpected response. Please try again.';
}
