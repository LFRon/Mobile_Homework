import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../widgets/user_avatar.dart';
import '../profile_edit_controller.dart';

/// 头像编辑控件：点击选择图片并上传，展示上传中与本地预览状态。
class AvatarEditor extends StatelessWidget {
  const AvatarEditor({
    super.key,
    required this.controller,
    required this.onPick,
  });

  final ProfileEditController controller;
  final VoidCallback onPick;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Obx(() {
      final uploading = controller.uploadingAvatar.value;
      final saving = controller.saving.value;
      final localPreview = controller.localPreview.value;
      final user = controller.app.user.value;
      final imageUrl = controller.app.fileUrl(controller.avatarFilename.value);
      final enabled = !uploading && !saving;

      return Column(
        children: [
          InkWell(
            onTap: enabled ? onPick : null,
            customBorder: const CircleBorder(),
            child: Stack(
              alignment: Alignment.center,
              children: [
                UserAvatar(
                  radius: 48,
                  localBytes: localPreview,
                  imageUrl: imageUrl,
                  name: user?.displayName,
                ),
                if (uploading)
                  Container(
                    width: 96,
                    height: 96,
                    decoration: const BoxDecoration(
                      color: Colors.black38,
                      shape: BoxShape.circle,
                    ),
                    child: const Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    ),
                  ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: colorScheme.primary,
                    child: Icon(
                      Icons.camera_alt_outlined,
                      size: 17,
                      color: colorScheme.onPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          TextButton.icon(
            onPressed: enabled ? onPick : null,
            icon: Icon(uploading ? Icons.cloud_upload_outlined : Icons.photo_library_outlined, size: 18),
            label: Text(uploading ? '头像上传中…' : '点击更换头像'),
          ),
        ],
      );
    });
  }
}
