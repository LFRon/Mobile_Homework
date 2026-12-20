import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/api/api_exception.dart';
import '../../backend/app_state.dart';
import '../../backend/models/address.dart';
import '../../backend/models/site.dart';

/// 种植场地新增/编辑页控制器。
class SiteFormController extends GetxController {
  SiteFormController(this.app, {this.initial});

  final AppState app;

  /// 编辑时的原始地块；null 表示新增。
  final Site? initial;

  final siteNameController = TextEditingController();
  final cropsController = TextEditingController();
  final addressController = TextEditingController();
  final iotDeviceIdController = TextEditingController();

  static const List<String> defaultTypes = ['露天种植', '大棚种植'];

  final type = '露天种植'.obs;
  final saving = false.obs;

  bool get isEditing => initial?.id != null;

  @override
  void onInit() {
    super.onInit();
    final site = initial;
    if (site != null) {
      siteNameController.text = site.siteName;
      cropsController.text = site.crops;
      addressController.text = site.address;
      iotDeviceIdController.text = site.iotDeviceId;
      final currentType = site.type.trim();
      if (currentType.isNotEmpty) {
        type.value = currentType;
      }
    }
  }

  @override
  void onClose() {
    siteNameController.dispose();
    cropsController.dispose();
    addressController.dispose();
    iotDeviceIdController.dispose();
    super.onClose();
  }

  void selectType(String value) {
    type.value = value;
  }

  /// 把地址簿中选中的地址填入地块地址输入框。
  void applyAddress(Address address) {
    addressController.text = address.addressDetail;
  }

  /// 保存地块；成功返回 null，否则返回错误信息。
  Future<String?> save() async {
    if (saving.value) {
      return null;
    }
    final siteName = siteNameController.text.trim();
    final crops = cropsController.text.trim();
    final address = addressController.text.trim();
    final iotDeviceId = iotDeviceIdController.text.trim();

    if (siteName.isEmpty) {
      return '请输入地块名称';
    }
    if (crops.isEmpty) {
      return '请输入种植作物';
    }
    if (address.isEmpty) {
      return '请输入地块地址，或从地址簿选择';
    }

    saving.value = true;
    try {
      final site = Site(
        id: initial?.id,
        userName: initial?.userName ?? app.user.value?.userName,
        siteName: siteName,
        type: type.value,
        iotDeviceId: iotDeviceId,
        address: address,
        crops: crops,
      );
      if (isEditing) {
        await app.siteService.update(site);
      } else {
        await app.siteService.add(site);
      }
      return null;
    } on ApiException catch (exception) {
      return exception.message;
    } catch (_) {
      return '保存地块失败，请稍后重试';
    } finally {
      saving.value = false;
    }
  }
}
