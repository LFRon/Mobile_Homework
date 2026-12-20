import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../widgets/app_text_field.dart';
import '../login_controller.dart';

/// 登录页可折叠的服务器地址设置区（真机调试时修改为电脑局域网 IP）。
class ServerAddressField extends StatelessWidget {
  const ServerAddressField({super.key, required this.controller});

  final LoginController controller;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final expanded = controller.showServerSettings.value;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Align(
            alignment: Alignment.centerRight,
            child: TextButton.icon(
              onPressed: controller.toggleServerSettings,
              icon: Icon(expanded ? Icons.expand_less : Icons.settings_outlined, size: 18),
              label: Text(expanded ? '收起服务器设置' : '服务器设置'),
            ),
          ),
          if (expanded) ...[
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
          ],
        ],
      );
    });
  }
}
