import 'package:material_ui/material_ui.dart';

import '../../../widgets/app_text_field.dart';
import '../site_form_controller.dart';

/// 种植作物输入框。
class SiteCropsField extends StatelessWidget {
  const SiteCropsField({super.key, required this.controller});

  final SiteFormController controller;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller.cropsController,
      label: '种植作物',
      hintText: '例如：大蒜、小麦',
      prefixIcon: const Icon(Icons.grass_outlined),
      maxLength: 30,
      textInputAction: TextInputAction.next,
      enabled: !controller.saving.value,
    );
  }
}
