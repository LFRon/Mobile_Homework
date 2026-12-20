import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../widgets/app_text_field.dart';
import '../profile_edit_controller.dart';

/// 个人资料表单字段：昵称、手机号、真实姓名、联系地址。
class ProfileFields extends StatelessWidget {
  const ProfileFields({super.key, required this.controller});

  final ProfileEditController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final enabled = !controller.saving.value && !controller.uploadingAvatar.value;
      return Column(
        children: [
          AppTextField(
            controller: controller.nickNameController,
            label: '昵称',
            hintText: '用于界面展示的名字',
            prefixIcon: const Icon(Icons.face_outlined),
            maxLength: 20,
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
            controller: controller.realNameController,
            label: '真实姓名（选填）',
            hintText: '例如：李四',
            prefixIcon: const Icon(Icons.person_outline),
            maxLength: 20,
            textInputAction: TextInputAction.next,
            enabled: enabled,
          ),
          const SizedBox(height: 4),
          AppTextField(
            controller: controller.addressController,
            label: '联系地址（选填）',
            hintText: '例如：山东省青岛市',
            prefixIcon: const Icon(Icons.home_outlined),
            maxLines: 2,
            maxLength: 100,
            enabled: enabled,
          ),
        ],
      );
    });
  }
}
