/// 后端连接配置：服务器地址规范化与静态资源 URL 拼接。
///
/// 默认地址可通过编译期参数覆盖：
/// `flutter run --dart-define=API_BASE_URL=http://192.168.1.10:9090`
class BackendConfig {
  const BackendConfig._();

  /// Android 模拟器访问宿主机 localhost 的默认地址。
  /// 真机调试时在登录页“服务器设置”中修改为电脑的局域网 IP。
  static const String defaultBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:9090',
  );

  /// 将用户输入整理为规范的 baseUrl（补全协议、去除末尾斜杠）。
  static String normalizeBaseUrl(String raw) {
    var url = raw.trim();
    if (url.isEmpty) {
      return defaultBaseUrl;
    }
    if (!url.startsWith('http://') && !url.startsWith('https://')) {
      url = 'http://$url';
    }
    while (url.endsWith('/')) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  /// 将后端返回的文件名拼成可访问的静态资源地址。
  static String fileUrl(String baseUrl, String? filename) {
    final name = (filename ?? '').trim();
    if (name.isEmpty) {
      return '';
    }
    if (name.startsWith('http://') || name.startsWith('https://')) {
      return name;
    }
    final normalized = normalizeBaseUrl(baseUrl);
    final cleanName = name.startsWith('/') ? name.substring(1) : name;
    return '$normalized/file/$cleanName';
  }
}
