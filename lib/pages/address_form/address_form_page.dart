import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/app_state.dart';
import '../../backend/models/address.dart';
import '../../widgets/app_snack_bar.dart';
import '../../widgets/primary_button.dart';
import 'address_form_controller.dart';
import 'widgets/address_form_fields.dart';
import 'widgets/default_address_switch.dart';

/// 地址新增/编辑页。
class AddressFormPage extends StatefulWidget {
  const AddressFormPage({super.key, this.initial});

  /// 传入原始地址表示编辑，null 表示新增。
  final Address? initial;

  @override
  State<AddressFormPage> createState() => _AddressFormPageState();
}

class _AddressFormPageState extends State<AddressFormPage> {
  late final String _tag;
  late final AddressFormController _controller;

  @override
  void initState() {
    super.initState();
    _tag = 'address_form_${identityHashCode(this)}';
    _controller = Get.put<AddressFormController>(
      AddressFormController(Get.find<AppState>(), initial: widget.initial),
      tag: _tag,
    );
  }

  @override
  void dispose() {
    Get.delete<AddressFormController>(tag: _tag, force: true);
    super.dispose();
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
    showAppMessage(context, _controller.isEditing ? '地址已更新' : '地址已添加');
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(_controller.isEditing ? '编辑地址' : '新增地址')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AddressFormFields(controller: _controller),
              const SizedBox(height: 8),
              DefaultAddressSwitch(controller: _controller),
              const SizedBox(height: 20),
              Obx(
                () => PrimaryButton(
                  label: _controller.isEditing ? '保存修改' : '保存地址',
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
