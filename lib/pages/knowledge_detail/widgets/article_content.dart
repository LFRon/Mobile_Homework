import 'package:material_ui/material_ui.dart';

import '../../../widgets/app_card.dart';

/// 文章正文卡片（可长按选择复制）。
class ArticleContent extends StatelessWidget {
  const ArticleContent({super.key, required this.content});

  final String content;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AppCard(
      child: SelectableText(
        content.trim().isEmpty ? '暂无正文内容' : content.trim(),
        style: theme.textTheme.bodyLarge?.copyWith(height: 1.7),
      ),
    );
  }
}
