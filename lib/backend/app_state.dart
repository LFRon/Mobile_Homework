import 'dart:async';

import 'package:get/get.dart';
import 'package:http/http.dart' as http;

import 'api/api_client.dart';
import 'api/api_exception.dart';
import 'config/backend_config.dart';
import 'models/user.dart';
import 'services/address_service.dart';
import 'services/file_service.dart';
import 'services/knowledge_service.dart';
import 'services/site_service.dart';
import 'services/user_service.dart';
import 'storage/session_storage.dart';

/// 后端聚合状态：管理服务器地址、登录会话与当前用户，
/// 并向界面层暴露各业务模块的后端服务。
///
/// 该层不依赖任何页面/控件，页面控制器通过它调用后端。
class AppState extends GetxController {
  AppState({SessionStorage? storage, http.Client? httpClient})
    : _storage = storage ?? SessionStorage() {
    apiClient = ApiClient(
      httpClient: httpClient,
      baseUrlProvider: () => baseUrl.value,
      tokenProvider: () => token.value,
    );
    apiClient.onUnauthorized = _handleUnauthorized;
    userService = UserService(apiClient);
    addressService = AddressService(apiClient);
    siteService = SiteService(apiClient);
    knowledgeService = KnowledgeService(apiClient);
    fileService = FileService(apiClient);
  }

  final SessionStorage _storage;

  late final ApiClient apiClient;
  late final UserService userService;
  late final AddressService addressService;
  late final SiteService siteService;
  late final KnowledgeService knowledgeService;
  late final FileService fileService;

  /// 当前后端服务器地址。
  final baseUrl = BackendConfig.defaultBaseUrl.obs;

  /// 当前登录 token（null 表示未登录）。
  final RxnString token = RxnString();

  /// 当前登录用户资料。
  final Rxn<User> user = Rxn<User>();

  /// 是否已登录（界面根据它切换登录页/主页）。
  final isLoggedIn = false.obs;

  /// 启动恢复会话是否完成。
  final ready = false.obs;

  bool get hasToken => (token.value ?? '').isNotEmpty;

  /// 应用启动时恢复本地保存的服务器地址与登录态。
  Future<void> bootstrap() async {
    try {
      final savedBaseUrl = await _storage.loadBaseUrl();
      if (savedBaseUrl != null && savedBaseUrl.trim().isNotEmpty) {
        baseUrl.value = BackendConfig.normalizeBaseUrl(savedBaseUrl);
      }
      final savedToken = await _storage.loadToken();
      if (savedToken != null && savedToken.trim().isNotEmpty) {
        token.value = savedToken;
        try {
          final profile = await userService.fetchProfile();
          user.value = profile;
          isLoggedIn.value = true;
        } catch (_) {
          // token 失效或服务器暂不可用：清理登录态回到登录页。
          await _clearSession();
        }
      }
    } finally {
      ready.value = true;
    }
  }

  /// 更新并持久化服务器地址。
  Future<void> setBaseUrl(String serverUrl) async {
    final normalized = BackendConfig.normalizeBaseUrl(serverUrl);
    baseUrl.value = normalized;
    await _storage.saveBaseUrl(normalized);
  }

  /// 登录：保存服务器地址 → 获取 token → 拉取个人资料。
  Future<void> login({
    required String username,
    required String password,
    required String serverUrl,
  }) async {
    await setBaseUrl(serverUrl);

    final newToken = await userService.login(
      username: username,
      password: password,
    );
    token.value = newToken;
    await _storage.saveToken(newToken);

    try {
      final profile = await userService.fetchProfile();
      user.value = profile;
      isLoggedIn.value = true;
    } catch (_) {
      await _clearSession();
      rethrow;
    }
  }

  /// 注册新用户（注册成功后由调用方继续调用 [login]）。
  Future<void> register({
    required String userName,
    required String password,
    required String nickName,
    required String phone,
    String? realName,
  }) {
    return userService.register(
      userName: userName,
      password: password,
      nickName: nickName,
      phone: phone,
      realName: realName,
    );
  }

  /// 重新拉取当前用户资料。
  Future<void> refreshProfile() async {
    if (!hasToken) {
      throw const ApiException('登录已过期，请重新登录', isUnauthorized: true);
    }
    final profile = await userService.fetchProfile();
    user.value = profile;
  }

  /// 修改资料：后端会返回新 token，需要替换本地 token 并刷新用户信息。
  Future<User> updateProfile(User updated) async {
    final newToken = await userService.updateProfile(updated);
    token.value = newToken;
    await _storage.saveToken(newToken);
    final fresh = await userService.fetchProfile();
    user.value = fresh;
    return fresh;
  }

  /// 上传头像，返回后端生成的文件名。
  Future<String> uploadAvatar({
    required List<int> bytes,
    required String filename,
  }) {
    return fileService.uploadAvatar(bytes: bytes, filename: filename);
  }

  /// 将后端文件名转换成可访问的完整地址。
  String fileUrl(String? filename) {
    return BackendConfig.fileUrl(baseUrl.value, filename);
  }

  /// 退出登录：清除本地 token 与用户信息（保留服务器地址）。
  Future<void> logout() async {
    await _clearSession();
  }

  Future<void> _clearSession() async {
    token.value = null;
    user.value = null;
    isLoggedIn.value = false;
    await _storage.clearToken();
  }

  void _handleUnauthorized() {
    if (hasToken) {
      unawaited(logout());
    }
  }
}
