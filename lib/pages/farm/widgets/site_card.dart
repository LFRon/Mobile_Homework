import 'package:material_ui/material_ui.dart';

import '../../../backend/models/site.dart';
import '../../../widgets/app_card.dart';
import '../../../widgets/info_row.dart';
import '../../../widgets/tag_chip.dart';

/// 单个种植场地卡片：展示地块信息并提供编辑/删除操作。
class SiteCard extends StatelessWidget {
  const SiteCard({
    super.key,
    required this.site,
    required this.onEdit,
    required this.onDelete,
    this.deleting = false,
  });

  final Site site;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final bool deleting;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  site.siteName.isEmpty ? '未命名地块' : site.siteName,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              if (site.type.trim().isNotEmpty) ...[
                const SizedBox(width: 8),
                TagChip(label: site.type.trim()),
              ],
            ],
          ),
          const SizedBox(height: 12),
          InfoRow(icon: Icons.grass_outlined, text: site.crops.isEmpty ? '未填写作物' : site.crops),
          const SizedBox(height: 8),
          InfoRow(
            icon: Icons.place_outlined,
            text: site.address.isEmpty ? '未填写地址' : site.address,
          ),
          if (site.iotDeviceId.trim().isNotEmpty) ...[
            const SizedBox(height: 8),
            InfoRow(
              icon: Icons.sensors_outlined,
              text: '已绑定设备 ${site.iotDeviceId.trim()}',
            ),
          ],
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton.icon(
                onPressed: deleting ? null : onEdit,
                icon: const Icon(Icons.edit_outlined, size: 18),
                label: const Text('编辑'),
              ),
              const SizedBox(width: 4),
              TextButton.icon(
                onPressed: deleting ? null : onDelete,
                style: TextButton.styleFrom(foregroundColor: colorScheme.error),
                icon: deleting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.delete_outline, size: 18),
                label: Text(deleting ? '删除中' : '删除'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
