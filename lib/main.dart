import 'package:get/get.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import 'app/app.dart';
import 'app/app_bindings.dart';
import 'backend/app_state.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 先恢复本地会话（服务器地址、token 与个人资料），再注入页面控制器。
  final appState = Get.put<AppState>(AppState(), permanent: true);
  await appState.bootstrap();
  AppBindings().dependencies();

  runApp(
    LiquidGlassWidgets.wrap(
      brightnessResolver: Theme.maybeBrightnessOf,
      child: const FarmApp(),
    ),
  );
}
