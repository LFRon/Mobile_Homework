import 'package:material_ui/material_ui.dart';

import '../../../backend/models/user.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/info_row.dart';
import '../../../widgets/tag_chip.dart';
import '../../../widgets/user_avatar.dart';

/// “我的”页顶部个人资料卡片：头像、昵称、账号、角色与手机号。
class ProfileHeaderCard extends StatelessWidget {
  const ProfileHeaderCard({
    super.key,
    required this.user,
    required this.avatarUrl,
  });

  final User user;
  final String avatarUrl;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final phone = (user.phone ?? '').trim();

    return AppCard(
      color: colorScheme.primaryContainer,
      padding: const EdgeInsets.all(18),
      child: Row(
        children: [
          UserAvatar(
            imageUrl: avatarUrl,
            name: user.displayName,
            radius: 34,
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName,
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: colorScheme.onPrimaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        '账号：${user.userName}',
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colorScheme.onPrimaryContainer.withValues(
                            alpha: 0.85,
                          ),
                        ),
                      ),
                    ),
                    if (user.roleLabel.isNotEmpty) ...[
                      const SizedBox(width: 8),
                      TagChip(
                        label: user.roleLabel,
                        backgroundColor: colorScheme.surface.withValues(
                          alpha: 0.75,
                        ),
                        foregroundColor: colorScheme.primary,
                      ),
                    ],
                  ],
                ),
                if (phone.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  InfoRow(
                    icon: Icons.phone_iphone_outlined,
                    text: phone,
                    iconColor: colorScheme.onPrimaryContainer,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
