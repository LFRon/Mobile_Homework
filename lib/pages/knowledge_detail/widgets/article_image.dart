import 'package:material_ui/material_ui.dart';

import '../../../widgets/network_image_box.dart';

/// 文章配图：加载失败时展示占位图。
class ArticleImage extends StatelessWidget {
  const ArticleImage({super.key, required this.url});

  final String url;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: NetworkImageBox(
        url: url,
        width: double.infinity,
        height: 190,
        fit: BoxFit.cover,
      ),
    );
  }
}
