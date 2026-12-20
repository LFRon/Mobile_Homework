import 'package:get/get.dart';

import '../../backend/api/api_exception.dart';
import '../../backend/app_state.dart';
import '../../backend/models/site.dart';

/// 我的农场页控制器：加载、删除当前用户的种植场地。
class FarmController extends GetxController {
  FarmController(this.app);

  final AppState app;

  final sites = <Site>[].obs;
  final loading = false.obs;
  final error = RxnString();
  final deletingId = RxnInt();

  /// 拉取当前用户的全部地块。
  Future<void> load({bool showLoading = true}) async {
    if (showLoading) {
      loading.value = true;
    }
    error.value = null;
    try {
      final list = await app.siteService.fetchAll();
      sites.assignAll(list);
    } on ApiException catch (exception) {
      error.value = exception.message;
    } catch (_) {
      error.value = '加载地块失败，请检查网络后重试';
    } finally {
      if (showLoading) {
        loading.value = false;
      }
    }
  }

  /// 删除指定地块；成功返回 null，否则返回错误信息。
  Future<String?> deleteSite(int id) async {
    if (deletingId.value != null) {
      return null;
    }
    deletingId.value = id;
    try {
      await app.siteService.delete(id);
      sites.removeWhere((site) => site.id == id);
      return null;
    } on ApiException catch (exception) {
      return exception.message;
    } catch (_) {
      return '删除地块失败，请稍后重试';
    } finally {
      deletingId.value = null;
    }
  }
}
