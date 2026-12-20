import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../backend/app_state.dart';
import 'app_router.dart';
import 'app_theme.dart';
import 'auth_gate.dart';

/// 应用根组件：Material Design 主题 + 集中式路由 + 登录态驱动的首页。
class FarmApp extends StatefulWidget {
  const FarmApp({super.key});

  @override
  State<FarmApp> createState() => _FarmAppState();
}

class _FarmAppState extends State<FarmApp> {
  Worker? _authWorker;

  @override
  void initState() {
    super.initState();
    final app = Get.find<AppState>();
    // 登录态失效（主动退出或 token 过期）时收起所有弹出页面，回到根路由。
    _authWorker = ever<bool>(app.isLoggedIn, (loggedIn) {
      if (!loggedIn) {
        AppRouter.navigatorKey.currentState?.popUntil((route) => route.isFirst);
      }
    });
  }

  @override
  void dispose() {
    _authWorker?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '农场助手',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      navigatorKey: AppRouter.navigatorKey,
      home: const AuthGate(),
      onGenerateRoute: AppRouter.onGenerateRoute,
      builder: (context, child) =>
          Material(type: MaterialType.transparency, child: child!),
    );
  }
}
