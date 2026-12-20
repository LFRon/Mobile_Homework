import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../farm/farm_page.dart';
import '../knowledge/knowledge_page.dart';
import '../profile/profile_page.dart';
import 'home_controller.dart';
import 'widgets/home_nav_bar.dart';

/// 应用主页外壳：底部悬浮玻璃导航 + 三个常驻 Tab 页面。
class HomePage extends GetView<HomeController> {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Obx(
        () => IndexedStack(
          index: controller.selectedIndex.value,
          children: const [
            FarmPage(),
            KnowledgePage(),
            ProfilePage(),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Obx(
          () => HomeNavBar(
            selectedIndex: controller.selectedIndex.value,
            onSelected: controller.select,
          ),
        ),
      ),
    );
  }
}
