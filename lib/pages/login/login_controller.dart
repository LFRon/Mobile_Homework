import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/api/api_exception.dart';
import '../../backend/app_state.dart';

/// 登录页控制器：负责表单输入状态与登录请求编排。
class LoginController extends GetxController {
  LoginController(this.app);

  final AppState app;

  final usernameController = TextEditingController();
  final passwordController = TextEditingController();
  final serverController = TextEditingController();

  final obscurePassword = true.obs;
  final submitting = false.obs;
  final showServerSettings = false.obs;
  final errorText = RxnString();

  @override
  void onInit() {
    super.onInit();
    serverController.text = app.baseUrl.value;
  }

  @override
  void onClose() {
    usernameController.dispose();
    passwordController.dispose();
    serverController.dispose();
    super.onClose();
  }

  void toggleObscurePassword() {
    obscurePassword.toggle();
  }

  void toggleServerSettings() {
    showServerSettings.toggle();
  }

  /// 一键填入 SQL 种子数据中的演示账号。
  void fillDemoAccount() {
    usernameController.text = 'lisi';
    passwordController.text = 'qst123456';
    errorText.value = null;
  }

  Future<void> submit() async {
    if (submitting.value) {
      return;
    }
    errorText.value = null;

    final username = usernameController.text.trim();
    final password = passwordController.text;
    final serverUrl = serverController.text.trim();

    if (username.isEmpty) {
      errorText.value = '请输入账号';
      return;
    }
    if (password.isEmpty) {
      errorText.value = '请输入密码';
      return;
    }
    if (serverUrl.isEmpty) {
      errorText.value = '请输入服务器地址';
      return;
    }

    submitting.value = true;
    try {
      await app.login(
        username: username,
        password: password,
        serverUrl: serverUrl,
      );
    } on ApiException catch (error) {
      errorText.value = error.message;
    } catch (_) {
      errorText.value = '登录失败，请稍后重试';
    } finally {
      submitting.value = false;
    }
  }
}
