import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../backend/app_state.dart';
import '../pages/home/home_page.dart';
import '../pages/login/login_page.dart';
import 'widgets/bootstrap_splash.dart';

/// 登录态入口：根据会话状态在启动页、登录页与主页之间切换。
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppState>();
    return Obx(() {
      if (!app.ready.value) {
        return const BootstrapSplash();
      }
      if (app.isLoggedIn.value) {
        return const HomePage();
      }
      return const LoginPage();
    });
  }
}
