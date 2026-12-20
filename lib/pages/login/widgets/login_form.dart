import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../widgets/app_text_field.dart';
import '../../../widgets/primary_button.dart';
import '../login_controller.dart';
import 'server_address_field.dart';

/// 登录表单：账号、密码、服务器设置、登录按钮与注册入口。
class LoginForm extends StatelessWidget {
  const LoginForm({
    super.key,
    required this.controller,
    required this.onRegister,
  });

  final LoginController controller;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppTextField(
          controller: controller.usernameController,
          label: '账号',
          hintText: '请输入账号',
          prefixIcon: const Icon(Icons.person_outline),
          textInputAction: TextInputAction.next,
          autofillHints: const [AutofillHints.username],
        ),
        const SizedBox(height: 16),
        Obx(
          () => AppTextField(
            controller: controller.passwordController,
            label: '密码',
            hintText: '请输入密码',
            prefixIcon: const Icon(Icons.lock_outline),
            obscureText: controller.obscurePassword.value,
            textInputAction: TextInputAction.done,
            autofillHints: const [AutofillHints.password],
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
        ServerAddressField(controller: controller),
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
            label: '登录',
            loading: controller.submitting.value,
            onPressed: controller.submit,
          ),
        ),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextButton.icon(
              onPressed: controller.submitting.value
                  ? null
                  : controller.fillDemoAccount,
              icon: const Icon(Icons.bolt_outlined, size: 18),
              label: const Text('填入演示账号'),
            ),
            Text(
              '·',
              style: TextStyle(color: colorScheme.outline),
            ),
            TextButton(
              onPressed: controller.submitting.value ? null : onRegister,
              child: const Text('注册新账号'),
            ),
          ],
        ),
        Text(
          '演示账号：lisi / qst123456',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}
