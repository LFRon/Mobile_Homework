import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/app_state.dart';
import '../../widgets/app_snack_bar.dart';
import '../../widgets/primary_button.dart';
import 'profile_edit_controller.dart';
import 'widgets/avatar_editor.dart';
import 'widgets/profile_fields.dart';

/// 编辑资料页：更换头像、修改昵称/手机号/真实姓名/联系地址。
class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({super.key});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  late final String _tag;
  late final ProfileEditController _controller;

  @override
  void initState() {
    super.initState();
    _tag = 'profile_edit_${identityHashCode(this)}';
    _controller = Get.put<ProfileEditController>(
      ProfileEditController(Get.find<AppState>()),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    Get.delete<ProfileEditController>(tag: _tag, force: true);
    super.dispose();
  }

  Future<void> _pickAvatar() async {
    final previous = _controller.avatarFilename.value;
    final error = await _controller.pickAndUploadAvatar();
    if (!mounted) {
      return;
    }
    if (error != null) {
      showAppMessage(context, error, isError: true);
      return;
    }
    final current = _controller.avatarFilename.value;
    if (current.isNotEmpty && current != previous) {
      showAppMessage(context, '头像已上传，点击“保存”后生效');
    }
  }

  Future<void> _save() async {
    final error = await _controller.save();
    if (!mounted) {
      return;
    }
    if (error != null) {
      showAppMessage(context, error, isError: true);
      return;
    }
    showAppMessage(context, '资料已更新');
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('编辑资料')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AvatarEditor(controller: _controller, onPick: _pickAvatar),
              const SizedBox(height: 16),
              ProfileFields(controller: _controller),
              const SizedBox(height: 16),
              Obx(
                () => PrimaryButton(
                  label: '保存',
                  loading: _controller.saving.value,
                  onPressed: _save,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
