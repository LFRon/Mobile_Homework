import 'package:material_ui/material_ui.dart';

import '../../../widgets/app_text_field.dart';
import '../site_form_controller.dart';

/// 地块名称输入框。
class SiteNameField extends StatelessWidget {
  const SiteNameField({super.key, required this.controller});

  final SiteFormController controller;

  @override
  Widget build(BuildContext context) {
    return AppTextField(
      controller: controller.siteNameController,
      label: '地块名称',
      hintText: '例如：东坡露天菜地',
      prefixIcon: const Icon(Icons.landscape_outlined),
      maxLength: 30,
      textInputAction: TextInputAction.next,
      enabled: !controller.saving.value,
    );
  }
}
