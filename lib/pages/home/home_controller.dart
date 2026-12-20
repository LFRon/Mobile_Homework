import 'package:get/get.dart';

/// 主页底部导航状态：我的农场 / 农技知识 / 我的。
class HomeController extends GetxController {
  static const int farmIndex = 0;
  static const int knowledgeIndex = 1;
  static const int profileIndex = 2;

  final selectedIndex = farmIndex.obs;

  void select(int index) {
    if (index == selectedIndex.value) {
      return;
    }
    selectedIndex.value = index;
  }
}
