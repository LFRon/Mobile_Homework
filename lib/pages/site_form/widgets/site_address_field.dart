import 'package:material_ui/material_ui.dart';

import '../../../widgets/app_text_field.dart';
import '../site_form_controller.dart';

/// 地块地址输入框 + 从地址簿选择按钮。
class SiteAddressField extends StatelessWidget {
  const SiteAddressField({
    super.key,
    required this.controller,
    required this.onPickAddress,
  });

  final SiteFormController controller;
  final VoidCallback onPickAddress;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppTextField(
          controller: controller.addressController,
          label: '地块地址',
          hintText: '可手动填写，也可从地址簿选择',
          prefixIcon: const Icon(Icons.place_outlined),
          maxLines: 2,
          maxLength: 100,
          enabled: !controller.saving.value,
        ),
        const SizedBox(height: 4),
        OutlinedButton.icon(
          onPressed: controller.saving.value ? null : onPickAddress,
          icon: const Icon(Icons.location_on_outlined, size: 18),
          label: const Text('从地址簿选择'),
        ),
      ],
    );
  }
}
