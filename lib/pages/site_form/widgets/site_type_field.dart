import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../site_form_controller.dart';

/// 种植类型选择（露天种植 / 大棚种植，兼容已有自定义类型）。
class SiteTypeField extends StatelessWidget {
  const SiteTypeField({super.key, required this.controller});

  final SiteFormController controller;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('种植类型', style: theme.textTheme.bodyMedium),
        const SizedBox(height: 8),
        Obx(() {
          final current = controller.type.value;
          final options = <String>{
            ...SiteFormController.defaultTypes,
            if (current.trim().isNotEmpty) current,
          }.toList();
          return SizedBox(
            width: double.infinity,
            child: SegmentedButton<String>(
              segments: [
                for (final option in options)
                  ButtonSegment<String>(
                    value: option,
                    label: Text(option),
                  ),
              ],
              selected: {current},
              showSelectedIcon: false,
              onSelectionChanged: controller.saving.value
                  ? null
                  : (selection) {
                      if (selection.isNotEmpty) {
                        controller.selectType(selection.first);
                      }
                    },
            ),
          );
        }),
      ],
    );
  }
}
