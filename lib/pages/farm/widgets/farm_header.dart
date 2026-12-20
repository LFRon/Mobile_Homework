import 'package:material_ui/material_ui.dart';

import '../../../backend/models/site.dart';

/// 农场页顶部欢迎卡片：问候语与地块/作物统计。
class FarmHeader extends StatelessWidget {
  const FarmHeader({super.key, required this.userName, required this.sites});

  final String userName;
  final List<Site> sites;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final cropCount = sites
        .map((site) => site.crops.trim())
        .where((crop) => crop.isNotEmpty)
        .toSet()
        .length;

    return Card(
      margin: EdgeInsets.zero,
      color: colorScheme.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundColor: colorScheme.primary,
              child: Icon(Icons.agriculture, color: colorScheme.onPrimary),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '你好，$userName',
                    style: theme.textTheme.titleMedium?.copyWith(
                      color: colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '共 ${sites.length} 块种植场地'
                    '${cropCount > 0 ? ' · 种植 $cropCount 种作物' : ''}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colorScheme.onPrimaryContainer.withValues(alpha: 0.85),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
