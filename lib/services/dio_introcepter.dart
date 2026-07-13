import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../config/dio_client.dart';
class AuthService {
  final Dio dio = DioClient.dio;
  final FlutterSecureStorage storage = const FlutterSecureStorage();
  AuthService() {
    if (dio.interceptors.whereType<InterceptorsWrapper>().isEmpty) {
      _setupInterceptor();
    }
  }

  void _setupInterceptor() {
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          final token = await storage.read(key: "accessToken");
          if (token != null) {
            options.headers["Authorization"] = "Bearer $token";
          }

          debugPrint("Inside request interceptor");

          handler.next(options);
        },
        onError: (e, handler) async {
          if (e.response?.statusCode == 401 &&
              !e.requestOptions.path.contains("/auth/refresh")) {

            bool success = await refreshToken();

            if (success) {
              final token = await storage.read(key: "accessToken");

              e.requestOptions.headers["Authorization"] =
              "Bearer $token";

              final response = await dio.fetch(e.requestOptions);

              return handler.resolve(response);
            }
          }

          handler.next(e);
        },
      ),
    );
  }

  Future<Map<String, dynamic>?> login(
      String username,
      String password,
      ) async {
    try {
      debugPrint("Inside auth service: ");
      final response = await dio.post(
        "auth/login",
        data: {
          "username": username,
          "password": password,
        },
      );

      print(response.statusCode);
      print(response.data);

      await storage.write(
        key: "accessToken",
        value: response.data["accessToken"],
      );

      await storage.write(
        key: "refreshToken",
        value: response.data["refreshToken"],
      );

      return response.data;
    } on DioException catch (e) {
      print("ERROR TYPE: ${e.type}");
      print("MESSAGE: ${e.message}");
      print("STATUS: ${e.response?.statusCode}");
      print("DATA: ${e.response?.data}");
      return null;
    }
  }

  Future<bool> refreshToken() async {
    try {
      final refreshToken = await storage.read(key: "refreshToken");

      if (refreshToken == null) return false;

      final response = await dio.post(
        "auth/refresh",
        data: {
          "refreshToken": refreshToken,
        },
      );

      await storage.write(
        key: "accessToken",
        value: response.data["accessToken"],
      );

      return true;
    } catch (_) {
      return false;
    }
  }
  Future<Map<String, dynamic>> fetchProfile() async {
    final response = await dio.get(
      "auth/me",
    );
    return response.data;
  }
  Future<void> logout() async {
    await storage.deleteAll();
  }
  Future<bool> isLoggedIn() async {
    final token = await storage.read(key: "accessToken");

    debugPrint("Access token");
    debugPrint(token.toString());
    return token != null && token.isNotEmpty;
  }
  Future<String?> getAccessToken() async {
    return await storage.read(key: "accessToken");
  }

  Future<String?> getRefreshToken() async {
    return await storage.read(key: "refreshToken");
  }
}