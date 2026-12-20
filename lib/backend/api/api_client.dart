import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/backend_config.dart';
import '../models/json_utils.dart';
import 'api_exception.dart';

/// 低层 HTTP 客户端：负责拼接地址、附加 token、解析后端统一 Result 结构。
///
/// 后端统一返回：`{flag, code, message, data}`，`flag == true`（或
/// `code == 20000`）表示成功，此时返回 [Result.data]。
class ApiClient {
  ApiClient({
    http.Client? httpClient,
    required this.baseUrlProvider,
    required this.tokenProvider,
  }) : _http = httpClient ?? http.Client();

  final http.Client _http;
  final String Function() baseUrlProvider;
  final String? Function() tokenProvider;

  /// 登录态失效时的回调（由 AppState 注入，用于清理会话）。
  void Function()? onUnauthorized;

  static const Duration _timeout = Duration(seconds: 15);

  Future<dynamic> get(String path, {bool auth = true}) {
    return _request('GET', path, auth: auth);
  }

  Future<dynamic> post(String path, {Object? body, bool auth = true}) {
    return _request('POST', path, body: body, auth: auth);
  }

  Future<dynamic> put(String path, {Object? body, bool auth = true}) {
    return _request('PUT', path, body: body, auth: auth);
  }

  Future<dynamic> delete(String path, {bool auth = true}) {
    return _request('DELETE', path, auth: auth);
  }

  /// 上传 multipart 文件，返回后端生成的资源文件名。
  Future<String> uploadFile(
    String path, {
    required List<int> bytes,
    required String filename,
    String field = 'file',
    bool auth = false,
  }) async {
    try {
      final request = http.MultipartRequest('POST', _resolve(path));
      final token = tokenProvider();
      if (auth && token != null && token.isNotEmpty) {
        request.headers['Authorization'] = token;
      }
      request.files.add(
        http.MultipartFile.fromBytes(field, bytes, filename: filename),
      );
      final streamed = await _http.send(request).timeout(_timeout);
      final response = await http.Response.fromStream(streamed);
      final data = _decodeResponse(response);
      return data == null ? '' : '$data';
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('请求超时，请检查服务器地址和网络连接');
    } catch (_) {
      throw const ApiException('无法连接服务器，请检查服务器地址和网络连接');
    }
  }

  Future<dynamic> _request(
    String method,
    String path, {
    Object? body,
    required bool auth,
  }) async {
    try {
      final request = http.Request(method, _resolve(path));
      request.headers['Accept'] = 'application/json';
      final token = tokenProvider();
      if (auth && token != null && token.isNotEmpty) {
        // 后端 JWT 过滤器直接解析 Authorization 原始值，不能加 Bearer 前缀。
        request.headers['Authorization'] = token;
      }
      if (body != null) {
        // 后端登录过滤器严格比较 Content-Type，这里固定为 application/json。
        request.headers['Content-Type'] = 'application/json';
        request.bodyBytes = utf8.encode(jsonEncode(body));
      }
      final streamed = await _http.send(request).timeout(_timeout);
      final response = await http.Response.fromStream(streamed).timeout(
        _timeout,
      );
      return _decodeResponse(response);
    } on ApiException {
      rethrow;
    } on TimeoutException {
      throw const ApiException('请求超时，请检查服务器地址和网络连接');
    } catch (_) {
      throw const ApiException('无法连接服务器，请检查服务器地址和网络连接');
    }
  }

  Uri _resolve(String path) {
    final base = BackendConfig.normalizeBaseUrl(baseUrlProvider());
    return Uri.parse('$base$path');
  }

  dynamic _decodeResponse(http.Response response) {
    final statusCode = response.statusCode;
    final rawBody = utf8.decode(response.bodyBytes, allowMalformed: true);
    dynamic parsed;
    if (rawBody.trim().isNotEmpty) {
      try {
        parsed = jsonDecode(rawBody);
      } catch (_) {
        parsed = null;
      }
    }

    // 后端个别接口（如 GET /site/list）直接返回 JSON 数组，没有 Result 包装。
    if (parsed is List) {
      if (statusCode >= 200 && statusCode < 300) {
        return parsed;
      }
      throw ApiException(
        '服务器错误（HTTP $statusCode）',
        statusCode: statusCode,
        isUnauthorized: statusCode == 401,
      );
    }

    if (parsed is Map) {
      final map = Map<String, dynamic>.from(parsed);
      final code = jsonIntOrNull(map['code']);
      final message = jsonString(map['message'], fallback: '请求失败');
      final flag = jsonBool(map['flag'], fallback: code == 20000);
      final httpOk = statusCode >= 200 && statusCode < 300;

      if (httpOk && (flag || code == 20000)) {
        return map['data'];
      }

      final unauthorized = _looksUnauthorized(message) || statusCode == 401;
      if (unauthorized) {
        onUnauthorized?.call();
      }
      throw ApiException(
        message.isEmpty ? '请求失败' : message,
        code: code,
        statusCode: statusCode,
        isUnauthorized: unauthorized,
      );
    }

    if (statusCode < 200 || statusCode >= 300) {
      final unauthorized = statusCode == 401;
      if (unauthorized) {
        onUnauthorized?.call();
      }
      throw ApiException(
        '服务器错误（HTTP $statusCode）',
        statusCode: statusCode,
        isUnauthorized: unauthorized,
      );
    }

    throw const ApiException('服务器返回数据格式异常');
  }

  static bool _looksUnauthorized(String message) {
    return message.contains('未登录') || message.contains('登录已过期');
  }
}
