import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../widgets/app_text_field.dart';
import '../address_form_controller.dart';

/// 地址表单字段：收货人、手机号、详细地址。
class AddressFormFields extends StatelessWidget {
  const AddressFormFields({super.key, required this.controller});

  final AddressFormController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final enabled = !controller.saving.value;
      return Column(
        children: [
          AppTextField(
            controller: controller.consigneeController,
            label: '收货人',
            hintText: '例如：李四',
            helperText: '2-10 个字',
            prefixIcon: const Icon(Icons.person_outline),
            maxLength: 10,
            textInputAction: TextInputAction.next,
            enabled: enabled,
          ),
          const SizedBox(height: 4),
          AppTextField(
            controller: controller.phoneController,
            label: '手机号',
            hintText: '例如：13800138000',
            helperText: '13/14/15/17/18 开头的 11 位手机号',
            prefixIcon: const Icon(Icons.phone_iphone_outlined),
            keyboardType: TextInputType.phone,
            maxLength: 11,
            textInputAction: TextInputAction.next,
            enabled: enabled,
          ),
          const SizedBox(height: 4),
          AppTextField(
            controller: controller.detailController,
            label: '详细地址',
            hintText: '例如：山东省青岛市城阳区示范农场',
            helperText: '2-40 个字',
            prefixIcon: const Icon(Icons.place_outlined),
            maxLines: 3,
            maxLength: 40,
            enabled: enabled,
          ),
        ],
      );
    });
  }
}
