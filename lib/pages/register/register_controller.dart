import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/api/api_exception.dart';
import '../../backend/app_state.dart';
import '../../utils/validators.dart';

/// 注册页控制器：校验表单 → 注册 → 自动登录。
class RegisterController extends GetxController {
  RegisterController(this.app);

  final AppState app;

  final userNameController = TextEditingController();
  final passwordController = TextEditingController();
  final nickNameController = TextEditingController();
  final phoneController = TextEditingController();
  final realNameController = TextEditingController();
  final serverController = TextEditingController();

  final obscurePassword = true.obs;
  final submitting = false.obs;
  final errorText = RxnString();

  @override
  void onInit() {
    super.onInit();
    serverController.text = app.baseUrl.value;
  }

  @override
  void onClose() {
    serverController.dispose();
    userNameController.dispose();
    passwordController.dispose();
    nickNameController.dispose();
    phoneController.dispose();
    realNameController.dispose();
    super.onClose();
  }

  void toggleObscurePassword() {
    obscurePassword.toggle();
  }

  /// 提交注册并自动登录；成功返回 null，否则返回错误信息。
  Future<String?> submit() async {
    if (submitting.value) {
      return null;
    }
    errorText.value = null;

    final userName = userNameController.text.trim();
    final password = passwordController.text;
    final nickName = nickNameController.text.trim();
    final phone = phoneController.text.trim();
    final realName = realNameController.text.trim();
    final serverUrl = serverController.text.trim();

    final validationError =
        Validators.userName(userName) ??
        Validators.password(password) ??
        (nickName.isEmpty ? '请输入昵称' : null) ??
        Validators.phone(phone) ??
        (serverUrl.isEmpty ? '请输入服务器地址' : null);
    if (validationError != null) {
      errorText.value = validationError;
      return validationError;
    }

    submitting.value = true;
    try {
      await app.setBaseUrl(serverUrl);
      await app.register(
        userName: userName,
        password: password,
        nickName: nickName,
        phone: phone,
        realName: realName.isEmpty ? null : realName,
      );
      await app.login(
        username: userName,
        password: password,
        serverUrl: serverUrl,
      );
      return null;
    } on ApiException catch (error) {
      errorText.value = error.message;
      return error.message;
    } catch (_) {
      const message = '注册失败，请稍后重试';
      errorText.value = message;
      return message;
    } finally {
      submitting.value = false;
    }
  }
}
