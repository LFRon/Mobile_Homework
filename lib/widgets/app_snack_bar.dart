import 'package:material_ui/material_ui.dart';

/// 统一的底部提示（Material 默认 SnackBar 样式）。
void showAppMessage(BuildContext context, String message, {bool isError = false}) {
  final messenger = ScaffoldMessenger.of(context);
  final colorScheme = Theme.of(context).colorScheme;
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      backgroundColor: isError ? colorScheme.error : null,
      showCloseIcon: isError,
    ),
  );
}
