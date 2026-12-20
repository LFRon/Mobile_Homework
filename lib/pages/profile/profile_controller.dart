import 'package:get/get.dart';

import '../../backend/api/api_exception.dart';
import '../../backend/app_state.dart';

/// “我的”页控制器：下拉刷新当前用户资料。
class ProfileController extends GetxController {
  ProfileController(this.app);

  final AppState app;

  final refreshing = false.obs;

  /// 重新拉取用户资料；成功返回 null，否则返回错误信息。
  Future<String?> reloadProfile() async {
    if (refreshing.value) {
      return null;
    }
    refreshing.value = true;
    try {
      await app.refreshProfile();
      return null;
    } on ApiException catch (exception) {
      return exception.message;
    } catch (_) {
      return '刷新资料失败，请稍后重试';
    } finally {
      refreshing.value = false;
    }
  }
}
