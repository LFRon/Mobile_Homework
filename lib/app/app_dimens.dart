import 'package:material_ui/material_ui.dart';

/// 全局布局尺寸常量。
class AppDimens {
  const AppDimens._();

  /// 主页悬浮玻璃导航栏大致占用的高度（含上下内边距）。
  static const double glassNavBarHeight = 102;

  /// 主页 Tab 页面滚动内容底部留白，避免最后一项被悬浮导航栏遮挡。
  static EdgeInsets tabPagePadding(BuildContext context, {
    double top = 12,
    double horizontal = 16,
  }) {
    final bottom = glassNavBarHeight + MediaQuery.paddingOf(context).bottom + 16;
    return EdgeInsets.fromLTRB(horizontal, top, horizontal, bottom);
  }
}
