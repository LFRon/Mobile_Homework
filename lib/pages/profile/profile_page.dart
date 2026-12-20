import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_dimens.dart';
import '../../app/app_routes.dart';
import '../../widgets/app_snack_bar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/loading_view.dart';
import 'profile_controller.dart';
import 'widgets/logout_button.dart';
import 'widgets/profile_header_card.dart';
import 'widgets/profile_menu_tile.dart';

/// “我的”页（Tab）：个人资料、编辑资料、地址管理与退出登录。
class ProfilePage extends GetView<ProfileController> {
  const ProfilePage({super.key});

  Future<void> _refresh(BuildContext context) async {
    final error = await controller.reloadProfile();
    if (error != null && context.mounted) {
      showAppMessage(context, error, isError: true);
    }
  }

  Future<void> _logout(BuildContext context) async {
    final confirmed = await showConfirmDialog(
      context,
      title: '退出登录',
      message: '确定要退出当前账号吗？',
      confirmLabel: '退出',
      destructive: true,
    );
    if (!confirmed) {
      return;
    }
    await controller.app.logout();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('我的')),
      body: Obx(() {
        final user = controller.app.user.value;
        if (user == null) {
          return const LoadingView(message: '正在加载个人资料…');
        }
        final avatarUrl = controller.app.fileUrl(user.avatar);
        return RefreshIndicator(
          onRefresh: () => _refresh(context),
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: AppDimens.tabPagePadding(context),
            children: [
              ProfileHeaderCard(user: user, avatarUrl: avatarUrl),
              const SizedBox(height: 16),
              ProfileMenuTile(
                icon: Icons.edit_outlined,
                title: '编辑资料',
                subtitle: '修改头像、昵称、手机号与联系地址',
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.profileEdit),
              ),
              const SizedBox(height: 12),
              ProfileMenuTile(
                icon: Icons.location_on_outlined,
                title: '地址管理',
                subtitle: '管理常用地址，新增地块时可直接选用',
                onTap: () => Navigator.of(context).pushNamed(AppRoutes.addressList),
              ),
              const SizedBox(height: 24),
              LogoutButton(onPressed: () => _logout(context)),
            ],
          ),
        );
      }),
    );
  }
}
