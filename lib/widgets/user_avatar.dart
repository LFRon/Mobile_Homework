import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../utils/formatters.dart';

/// 用户头像组件：支持网络地址、本地预览字节与文字占位回退。
class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    this.imageUrl,
    this.localBytes,
    this.name,
    this.radius = 28,
  });

  final String? imageUrl;
  final Uint8List? localBytes;
  final String? name;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final size = radius * 2;

    Widget fallback() {
      return CircleAvatar(
        radius: radius,
        backgroundColor: colorScheme.primaryContainer,
        child: Text(
          avatarInitial(name),
          style: TextStyle(
            color: colorScheme.onPrimaryContainer,
            fontSize: radius * 0.8,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
    }

    final bytes = localBytes;
    if (bytes != null) {
      return ClipOval(
        child: Image.memory(
          bytes,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => fallback(),
        ),
      );
    }

    final url = (imageUrl ?? '').trim();
    if (url.isEmpty) {
      return fallback();
    }

    return ClipOval(
      child: Image.network(
        url,
        width: size,
        height: size,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => fallback(),
        loadingBuilder: (context, child, progress) {
          if (progress == null) {
            return child;
          }
          return fallback();
        },
      ),
    );
  }
}
