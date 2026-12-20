import '../api/api_client.dart';
import '../api/api_exception.dart';
import '../models/json_utils.dart';
import '../models/user.dart';

/// 用户模块接口：登录、注册、个人资料。
class UserService {
  const UserService(this._client);

  final ApiClient _client;

  /// 登录并返回 JWT token。
  Future<String> login({
    required String username,
    required String password,
  }) async {
    final data = await _client.post(
      '/user/login',
      body: <String, dynamic>{'username': username, 'password': password},
      auth: false,
    );
    if (data is String && data.isNotEmpty) {
      return data;
    }
    throw const ApiException('登录响应异常：未获取到登录凭证');
  }

  /// 注册新用户。
  Future<void> register({
    required String userName,
    required String password,
    required String nickName,
    required String phone,
    String? realName,
  }) async {
    final user = User(
      userName: userName,
      nickName: nickName,
      phone: phone,
      realName: realName,
    );
    await _client.post(
      '/user/add',
      body: user.toRegisterJson(password),
      auth: false,
    );
  }

  /// 获取当前登录用户资料。
  Future<User> fetchProfile() async {
    final data = await _client.get('/user/loginSelectByUsername');
    return User.fromJson(jsonMap(data));
  }

  /// 修改个人资料；后端返回新的 token。
  Future<String> updateProfile(User user) async {
    final data = await _client.post(
      '/user/loginUpdateByUsername',
      body: user.toUpdateJson(),
    );
    if (data is String && data.isNotEmpty) {
      return data;
    }
    throw const ApiException('资料已更新，但未获取到新的登录凭证，请重新登录');
  }
}
