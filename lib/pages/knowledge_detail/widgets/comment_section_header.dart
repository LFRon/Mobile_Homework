import 'package:material_ui/material_ui.dart';

/// 评论区标题：图标 + 评论数量。
class CommentSectionHeader extends StatelessWidget {
  const CommentSectionHeader({super.key, required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Icon(
          Icons.chat_bubble_outline,
          size: 20,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(width: 8),
        Text(
          '评论 ($count)',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}
