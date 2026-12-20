import 'package:material_ui/material_ui.dart';

import '../../../widgets/app_text_field.dart';
import '../site_form_controller.dart';

/// 物联网设备码输入框（选填）。
class SiteIotField extends StatelessWidget {
  const SiteIotField({super.key, required this.controller});

  final SiteFormController controller;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller.iotDeviceIdController,
      label: '物联网设备码（选填）',
      hintText: '例如：88886666',
      helperText: '留空表示暂不绑定；演示环境可填 88886666',
      prefixIcon: const Icon(Icons.sensors_outlined),
      maxLength: 30,
      textInputAction: TextInputAction.done,
      enabled: !controller.saving.value,
    );
  }
}
