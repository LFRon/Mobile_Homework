import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../address_form_controller.dart';

/// “设为默认地址”开关卡片。
class DefaultAddressSwitch extends StatelessWidget {
  const DefaultAddressSwitch({super.key, required this.controller});

  final AddressFormController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(
      () => Card(
        margin: EdgeInsets.zero,
        child: SwitchListTile(
          secondary: const Icon(Icons.star_outline),
          title: const Text('设为默认地址'),
          subtitle: const Text('默认地址会在新增地块时优先展示'),
          value: controller.isDefault.value,
          onChanged: controller.saving.value ? null : controller.setDefault,
        ),
      ),
    );
  }
}
