import 'package:get/get.dart';

import '../backend/app_state.dart';
import '../pages/farm/farm_controller.dart';
import '../pages/home/home_controller.dart';
import '../pages/knowledge/knowledge_controller.dart';
import '../pages/login/login_controller.dart';
import '../pages/profile/profile_controller.dart';

/// 应用级依赖注入：常驻的后端状态与各 Tab 页面控制器。
///
/// 弹出式子页面（表单、详情等）的控制器由各自页面在进入时创建、退出时释放。
class AppBindings extends Bindings {
  @override
  void dependencies() {
    final app = Get.isRegistered<AppState>()
        ? Get.find<AppState>()
        : Get.put<AppState>(AppState(), permanent: true);
    Get.put<LoginController>(LoginController(app), permanent: true);
    Get.put<HomeController>(HomeController(), permanent: true);
    Get.put<FarmController>(FarmController(app), permanent: true);
    Get.put<KnowledgeController>(KnowledgeController(app), permanent: true);
    Get.put<ProfileController>(ProfileController(app), permanent: true);
  }
}
