import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_dimens.dart';
import '../../app/app_routes.dart';
import '../../backend/app_state.dart';
import '../../backend/models/site.dart';
import '../../widgets/app_snack_bar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import 'farm_controller.dart';
import 'widgets/farm_error_banner.dart';
import 'widgets/farm_header.dart';
import 'widgets/site_card.dart';

/// 我的农场页（首页 Tab）：管理当前登录用户的种植场地。
class FarmPage extends StatefulWidget {
  const FarmPage({super.key});

  @override
  State<FarmPage> createState() => _FarmPageState();
}

class _FarmPageState extends State<FarmPage> {
  late final FarmController _controller;
  late final AppState _app;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<FarmController>();
    _app = Get.find<AppState>();
    _controller.load();
  }

  Future<void> _openForm({Site? site}) async {
    final saved = await Navigator.of(
      context,
    ).pushNamed(AppRoutes.siteForm, arguments: site);
    if (saved == true && mounted) {
      await _controller.load(showLoading: false);
    }
  }

  Future<void> _deleteSite(Site site) async {
    final id = site.id;
    if (id == null) {
      return;
    }
    final confirmed = await showConfirmDialog(
      context,
      title: '删除地块',
      message: '确定要删除“${site.siteName}”吗？删除后不可恢复。',
      confirmLabel: '删除',
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    final error = await _controller.deleteSite(id);
    if (!mounted) {
      return;
    }
    if (error != null) {
      showAppMessage(context, error, isError: true);
      return;
    }
    showAppMessage(context, '地块已删除');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('我的农场'),
        actions: [
          IconButton(
            tooltip: '刷新',
            onPressed: () => _controller.load(showLoading: false),
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            tooltip: '新增地块',
            onPressed: () => _openForm(),
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Obx(() => _buildBody(context)),
    );
  }

  Widget _buildBody(BuildContext context) {
    final sites = _controller.sites;
    final loading = _controller.loading.value;
    final error = _controller.error.value;

    if (loading && sites.isEmpty) {
      return const LoadingView(message: '正在加载地块…');
    }
    if (error != null && sites.isEmpty) {
      return ErrorView(message: error, onRetry: _controller.load);
    }
    if (sites.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _controller.load(showLoading: false),
        child: LayoutBuilder(
          builder: (context, constraints) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(
                height: constraints.maxHeight,
                child: EmptyView(
                  icon: Icons.landscape_outlined,
                  title: '还没有种植场地',
                  message: '点击下方按钮添加第一块地，\n记录地块位置、作物与设备信息。',
                  actionLabel: '新增地块',
                  onAction: () => _openForm(),
                ),
              ),
            ],
          ),
        ),
      );
    }

    final nickname = _app.user.value?.displayName ?? '农户';
    return RefreshIndicator(
      onRefresh: () => _controller.load(showLoading: false),
      child: ListView(
        padding: AppDimens.tabPagePadding(context),
        children: [
          FarmHeader(userName: nickname, sites: sites),
          if (error != null) ...[
            const SizedBox(height: 12),
            FarmErrorBanner(
              message: error,
              onRetry: () => _controller.load(showLoading: false),
            ),
          ],
          const SizedBox(height: 12),
          for (final site in sites)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SiteCard(
                site: site,
                deleting: _controller.deletingId.value == site.id,
                onEdit: () => _openForm(site: site),
                onDelete: () => _deleteSite(site),
              ),
            ),
        ],
      ),
    );
  }
}
