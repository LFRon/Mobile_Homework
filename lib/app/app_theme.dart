import 'package:material_ui/material_ui.dart';

/// 应用主题：保持 Material Design 3 默认组件样式，仅以农场绿作为种子色。
ThemeData buildAppTheme() {
  final colorScheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF2E7D32),
  );
  return ThemeData(
    colorScheme: colorScheme,
    appBarTheme: const AppBarTheme(centerTitle: false),
  );
}
