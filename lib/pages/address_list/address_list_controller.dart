import 'package:get/get.dart';

import '../../backend/api/api_exception.dart';
import '../../backend/app_state.dart';
import '../../backend/models/address.dart';

/// 地址管理 / 选择地址页控制器：加载、删除与设为默认。
class AddressListController extends GetxController {
  AddressListController(this.app, {this.selectMode = false});

  final AppState app;

  /// true 表示从地块表单进入，点击卡片会返回选中的地址。
  final bool selectMode;

  final addresses = <Address>[].obs;
  final loading = false.obs;
  final error = RxnString();
  final busyId = RxnInt();

  Future<void> load({bool showLoading = true}) async {
    if (showLoading) {
      loading.value = true;
    }
    error.value = null;
    try {
      final list = await app.addressService.fetchAll();
      addresses.assignAll(list);
    } on ApiException catch (exception) {
      error.value = exception.message;
    } catch (_) {
      error.value = '加载地址失败，请检查网络后重试';
    } finally {
      if (showLoading) {
        loading.value = false;
      }
    }
  }

  /// 删除地址并刷新列表（后端会自动补选默认地址）。
  Future<String?> deleteAddress(Address address) async {
    final id = address.id;
    if (id == null) {
      return '地址不存在';
    }
    if (busyId.value != null) {
      return null;
    }
    busyId.value = id;
    try {
      await app.addressService.delete(id);
    } on ApiException catch (exception) {
      busyId.value = null;
      return exception.message;
    } catch (_) {
      busyId.value = null;
      return '删除地址失败，请稍后重试';
    }

    try {
      final list = await app.addressService.fetchAll();
      addresses.assignAll(list);
    } catch (_) {
      addresses.removeWhere((item) => item.id == id);
    }
    busyId.value = null;
    return null;
  }

  /// 将指定地址设为默认。
  Future<String?> setDefault(Address address) async {
    if (address.id == null) {
      return '地址不存在';
    }
    if (busyId.value != null) {
      return null;
    }
    busyId.value = address.id;
    try {
      await app.addressService.setDefault(address);
      final list = await app.addressService.fetchAll();
      addresses.assignAll(list);
      return null;
    } on ApiException catch (exception) {
      return exception.message;
    } catch (_) {
      return '设置默认地址失败，请稍后重试';
    } finally {
      busyId.value = null;
    }
  }
}
