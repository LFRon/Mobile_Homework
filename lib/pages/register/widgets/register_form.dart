import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../widgets/app_text_field.dart';
import '../../../widgets/primary_button.dart';
import '../register_controller.dart';

/// 注册表单：账号、密码、昵称、手机号与真实姓名。
class RegisterForm extends StatelessWidget {
  const RegisterForm({
    super.key,
    required this.controller,
    required this.onSubmit,
  });

  final RegisterController controller;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: controller.userNameController,
          label: '账号',
          hintText: '例如：nonghu01',
          helperText: '字母开头，3-10 位字母或数字',
          prefixIcon: const Icon(Icons.badge_outlined),
          textInputAction: TextInputAction.next,
        ),
        const SizedBox(height: 12),
        Obx(
          () => AppTextField(
            controller: controller.passwordController,
            label: '密码',
            hintText: '例如：farm123456',
            helperText: '字母开头，6-18 位字母、数字或下划线',
            prefixIcon: const Icon(Icons.lock_outline),
            obscureText: controller.obscurePassword.value,
            textInputAction: TextInputAction.next,
            suffixIcon: IconButton(
              tooltip: controller.obscurePassword.value ? '显示密码' : '隐藏密码',
              onPressed: controller.toggleObscurePassword,
              icon: Icon(
                controller.obscurePassword.value
                    ? Icons.visibility_outlined
                    : Icons.visibility_off_outlined,
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        AppTextField(
          controller: controller.nickNameController,
          label: '昵称',
          hintText: '用于界面展示的名字',
          prefixIcon: const Icon(Icons.face_outlined),
          maxLength: 20,
          textInputAction: TextInputAction.next,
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
        ),
        const SizedBox(height: 4),
        AppTextField(
          controller: controller.realNameController,
          label: '真实姓名（选填）',
          hintText: '例如：李四',
          prefixIcon: const Icon(Icons.person_outline),
          maxLength: 20,
          textInputAction: TextInputAction.done,
        ),
        const SizedBox(height: 4),
        AppTextField(
          controller: controller.serverController,
          label: '服务器地址',
          hintText: 'http://192.168.1.5:9090',
          helperText: '模拟器默认 http://10.0.2.2:9090；真机请填电脑局域网 IP，端口 9090',
          prefixIcon: const Icon(Icons.dns_outlined),
          keyboardType: TextInputType.url,
          enabled: !controller.submitting.value,
        ),
        const SizedBox(height: 8),
        Obx(() {
          final error = controller.errorText.value;
          if (error == null) {
            return const SizedBox.shrink();
          }
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(
              error,
              style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.error),
            ),
          );
        }),
        Obx(
          () => PrimaryButton(
            label: '注册并登录',
            loading: controller.submitting.value,
            onPressed: onSubmit,
          ),
        ),
      ],
    );
  }
}
