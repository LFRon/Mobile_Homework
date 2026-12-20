import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/app_state.dart';
import '../../widgets/app_snack_bar.dart';
import 'register_controller.dart';
import 'widgets/register_form.dart';

/// 注册页：创建账号并自动登录，成功后回到根路由（主页）。
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  late final String _tag;
  late final RegisterController _controller;

  @override
  void initState() {
    super.initState();
    _tag = 'register_${identityHashCode(this)}';
    _controller = Get.put<RegisterController>(
      RegisterController(Get.find<AppState>()),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    Get.delete<RegisterController>(tag: _tag, force: true);
    super.dispose();
  }

  Future<void> _submit() async {
    final error = await _controller.submit();
    if (!mounted) {
      return;
    }
    if (error != null) {
      showAppMessage(context, error, isError: true);
      return;
    }
    showAppMessage(context, '注册成功，已自动登录');
    Navigator.of(context).popUntil((route) => route.isFirst);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('注册账号')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: RegisterForm(controller: _controller, onSubmit: _submit),
        ),
      ),
    );
  }
}
