import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import '../../backend/app_state.dart';
import '../../backend/models/address.dart';
import '../../backend/models/site.dart';
import '../../widgets/app_snack_bar.dart';
import '../../widgets/primary_button.dart';
import 'site_form_controller.dart';
import 'widgets/site_address_field.dart';
import 'widgets/site_crops_field.dart';
import 'widgets/site_iot_field.dart';
import 'widgets/site_name_field.dart';
import 'widgets/site_type_field.dart';

/// 种植场地新增/编辑页。
class SiteFormPage extends StatefulWidget {
  const SiteFormPage({super.key, this.initial});

  /// 传入原始地块表示编辑，null 表示新增。
  final Site? initial;

  @override
  State<SiteFormPage> createState() => _SiteFormPageState();
}

class _SiteFormPageState extends State<SiteFormPage> {
  late final String _tag;
  late final SiteFormController _controller;

  @override
  void initState() {
    super.initState();
    _tag = 'site_form_${identityHashCode(this)}';
    _controller = Get.put<SiteFormController>(
      SiteFormController(Get.find<AppState>(), initial: widget.initial),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    Get.delete<SiteFormController>(tag: _tag, force: true);
    super.dispose();
  }

  Future<void> _pickAddress() async {
    final selected = await Navigator.of(context).pushNamed(
      AppRoutes.addressList,
      arguments: const AddressListArgs(selectMode: true),
    );
    if (!mounted || selected is! Address) {
      return;
    }
    _controller.applyAddress(selected);
    showAppMessage(context, '已填入地址：${selected.addressDetail}');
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
    showAppMessage(context, _controller.isEditing ? '地块已更新' : '地块已添加');
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_controller.isEditing ? '编辑地块' : '新增地块')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SiteNameField(controller: _controller),
              const SizedBox(height: 12),
              SiteTypeField(controller: _controller),
              const SizedBox(height: 16),
              SiteCropsField(controller: _controller),
              const SizedBox(height: 12),
              SiteAddressField(
                controller: _controller,
                onPickAddress: _pickAddress,
              ),
              const SizedBox(height: 12),
              SiteIotField(controller: _controller),
              const SizedBox(height: 16),
              Obx(
                () => PrimaryButton(
                  label: _controller.isEditing ? '保存修改' : '保存地块',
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
