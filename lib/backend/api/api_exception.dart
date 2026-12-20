/// 后端请求异常：统一携带可直接展示给用户的中文信息。
class ApiException implements Exception {
  const ApiException(
    this.message, {
    this.code,
    this.statusCode,
    this.isUnauthorized = false,
  });

  /// 面向用户的错误描述。
  final String message;

  /// 后端业务状态码（如 20001）。
  final int? code;

  /// HTTP 状态码。
  final int? statusCode;

  /// 是否因未登录 / 登录失效导致。
  final bool isUnauthorized;

  @override
  String toString() => message;
}
