import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../backend/app_state.dart';
import '../../backend/models/address.dart';
import '../../widgets/app_snack_bar.dart';
import '../../widgets/confirm_dialog.dart';
import '../../widgets/empty_view.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import 'address_list_controller.dart';
import 'widgets/address_card.dart';
import 'widgets/address_select_hint.dart';

/// 地址管理 / 选择地址页。
class AddressListPage extends StatefulWidget {
  const AddressListPage({super.key, this.selectMode = false});

  /// true 表示选择地址模式：点击卡片返回该地址。
  final bool selectMode;

  @override
  State<AddressListPage> createState() => _AddressListPageState();
}

class _AddressListPageState extends State<AddressListPage> {
  late final String _tag;
  late final AddressListController _controller;

  @override
  void initState() {
    super.initState();
    _tag = 'address_list_${identityHashCode(this)}';
    _controller = Get.put<AddressListController>(
      AddressListController(
        Get.find<AppState>(),
        selectMode: widget.selectMode,
      ),
      tag: _tag,
    );
    _controller.load();
  }

  @override
  void dispose() {
    Get.delete<AddressListController>(tag: _tag, force: true);
    super.dispose();
  }

  Future<void> _openCreate() async {
    final saved = await Navigator.of(context).pushNamed(AppRoutes.addressForm);
    if (saved == true && mounted) {
      await _controller.load(showLoading: false);
    }
  }

  Future<void> _openEdit(Address address) async {
    final saved = await Navigator.of(
      context,
    ).pushNamed(AppRoutes.addressForm, arguments: address);
    if (saved == true && mounted) {
      await _controller.load(showLoading: false);
    }
  }

  Future<void> _delete(Address address) async {
    final confirmed = await showConfirmDialog(
      context,
      title: '删除地址',
      message: '确定要删除“${address.consignee} ${address.addressDetail}”吗？',
      confirmLabel: '删除',
      destructive: true,
    );
    if (!confirmed || !mounted) {
      return;
    }
    final error = await _controller.deleteAddress(address);
    if (!mounted) {
      return;
    }
    if (error != null) {
      showAppMessage(context, error, isError: true);
      return;
    }
    showAppMessage(context, '地址已删除');
  }

  Future<void> _setDefault(Address address) async {
    final error = await _controller.setDefault(address);
    if (!mounted) {
      return;
    }
    if (error != null) {
      showAppMessage(context, error, isError: true);
      return;
    }
    showAppMessage(context, '已设为默认地址');
  }

  void _select(Address address) {
    if (widget.selectMode) {
      Navigator.of(context).pop(address);
    } else {
      _openEdit(address);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.selectMode ? '选择地块地址' : '地址管理')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _openCreate,
        icon: const Icon(Icons.add_location_alt_outlined),
        label: const Text('新增地址'),
      ),
      body: Column(
        children: [
          if (widget.selectMode) const AddressSelectHint(),
          Expanded(child: Obx(() => _buildBody(context))),
        ],
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final addresses = _controller.addresses;
    final loading = _controller.loading.value;
    final error = _controller.error.value;

    if (loading && addresses.isEmpty) {
      return const LoadingView(message: '正在加载地址…');
    }
    if (error != null && addresses.isEmpty) {
      return ErrorView(message: error, onRetry: _controller.load);
    }
    if (addresses.isEmpty) {
      return RefreshIndicator(
        onRefresh: () => _controller.load(showLoading: false),
        child: LayoutBuilder(
          builder: (context, constraints) => ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            children: [
              SizedBox(
                height: constraints.maxHeight,
                child: EmptyView(
                  icon: Icons.location_off_outlined,
                  title: '还没有地址',
                  message: widget.selectMode
                      ? '先添加一条常用地址，再回来选择'
                      : '添加常用地址，新增地块时可直接选用',
                  actionLabel: '新增地址',
                  onAction: _openCreate,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: () => _controller.load(showLoading: false),
      child: ListView.separated(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 96),
        itemCount: addresses.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final address = addresses[index];
          return AddressCard(
            address: address,
            selectMode: widget.selectMode,
            busy: _controller.busyId.value == address.id,
            onTap: () => _select(address),
            onEdit: () => _openEdit(address),
            onDelete: () => _delete(address),
            onSetDefault: () => _setDefault(address),
          );
        },
      ),
    );
  }
}
