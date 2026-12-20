import 'package:material_ui/material_ui.dart';

/// 登录页背景装饰光斑：为液态玻璃卡片提供可折射的色彩层次。
class LoginGlowBlob extends StatelessWidget {
  const LoginGlowBlob({
    super.key,
    required this.color,
    required this.size,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}
