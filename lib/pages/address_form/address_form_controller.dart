import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/api/api_exception.dart';
import '../../backend/app_state.dart';
import '../../backend/models/address.dart';
import '../../utils/validators.dart';

/// 地址新增/编辑页控制器。
class AddressFormController extends GetxController {
  AddressFormController(this.app, {this.initial});

  final AppState app;

  /// 编辑时的原始地址；null 表示新增。
  final Address? initial;

  final consigneeController = TextEditingController();
  final phoneController = TextEditingController();
  final detailController = TextEditingController();

  final isDefault = false.obs;
  final saving = false.obs;

  bool get isEditing => initial?.id != null;

  @override
  void onInit() {
    super.onInit();
    final address = initial;
    if (address != null) {
      consigneeController.text = address.consignee;
      phoneController.text = address.phone;
      detailController.text = address.addressDetail;
      isDefault.value = address.isDefault;
    }
  }

  @override
  void onClose() {
    consigneeController.dispose();
    phoneController.dispose();
    detailController.dispose();
    super.onClose();
  }

  void setDefault(bool value) {
    isDefault.value = value;
  }

  /// 保存地址；成功返回 null，否则返回错误信息。
  Future<String?> save() async {
    if (saving.value) {
      return null;
    }
    final consignee = consigneeController.text.trim();
    final phone = phoneController.text.trim();
    final addressDetail = detailController.text.trim();

    final validationError =
        Validators.consignee(consignee) ??
        Validators.phone(phone) ??
        Validators.addressDetail(addressDetail);
    if (validationError != null) {
      return validationError;
    }

    final userName = app.user.value?.userName ?? '';
    saving.value = true;
    try {
      if (isEditing) {
        final updated = Address(
          id: initial!.id,
          ownName: (initial!.ownName ?? '').trim().isEmpty
              ? userName
              : initial!.ownName,
          consignee: consignee,
          phone: phone,
          addressDetail: addressDetail,
          isDefault: isDefault.value,
        );
        await app.addressService.update(updated);
        if (isDefault.value) {
          // 设为默认需要走单独接口，后端会同时清除其它默认地址。
          await app.addressService.setDefault(updated);
        }
      } else {
        final created = Address(
          ownName: userName,
          consignee: consignee,
          phone: phone,
          addressDetail: addressDetail,
          isDefault: isDefault.value,
        );
        await app.addressService.add(created);
      }
      return null;
    } on ApiException catch (exception) {
      return exception.message;
    } catch (_) {
      return '保存地址失败，请稍后重试';
    } finally {
      saving.value = false;
    }
  }
}
