import 'dart:typed_data';

import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/api/api_exception.dart';
import '../../backend/app_state.dart';
import '../../utils/validators.dart';

/// 编辑资料页控制器：头像选择上传与资料保存。
class ProfileEditController extends GetxController {
  ProfileEditController(this.app);

  final AppState app;
  final ImagePicker _picker = ImagePicker();

  final nickNameController = TextEditingController();
  final phoneController = TextEditingController();
  final realNameController = TextEditingController();
  final addressController = TextEditingController();

  /// 后端已保存的头像文件名。
  final avatarFilename = ''.obs;

  /// 上传过程中的本地预览字节。
  final Rxn<Uint8List> localPreview = Rxn<Uint8List>();

  final uploadingAvatar = false.obs;
  final saving = false.obs;

  /// 后端只接受这些扩展名（且区分大小写，统一转小写）。
  static const List<String> allowedExtensions = [
    'jpg',
    'gif',
    'png',
    'webp',
    'mp4',
  ];

  @override
  void onInit() {
    super.onInit();
    final user = app.user.value;
    if (user == null) {
      return;
    }
    nickNameController.text = user.nickName;
    phoneController.text = user.phone ?? '';
    realNameController.text = user.realName ?? '';
    addressController.text = user.address ?? '';
    avatarFilename.value = user.avatar ?? '';
  }

  @override
  void onClose() {
    nickNameController.dispose();
    phoneController.dispose();
    realNameController.dispose();
    addressController.dispose();
    super.onClose();
  }

  /// 从相册选择头像并上传；返回错误信息，取消选择或成功返回 null。
  Future<String?> pickAndUploadAvatar() async {
    if (uploadingAvatar.value || saving.value) {
      return null;
    }

    XFile? picked;
    Uint8List bytes;
    try {
      picked = await _picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (picked == null) {
        return null;
      }
      bytes = await picked.readAsBytes();
      if (bytes.isEmpty) {
        return '选择的图片无效，请重新选择';
      }
    } catch (_) {
      return '打开相册失败，请检查相册权限后重试';
    }

    final filename = _normalizeFilename(picked.name);
    localPreview.value = bytes;
    uploadingAvatar.value = true;
    try {
      final uploaded = await app.uploadAvatar(bytes: bytes, filename: filename);
      if (uploaded.isEmpty) {
        localPreview.value = null;
        return '头像上传失败：服务器未返回文件名';
      }
      avatarFilename.value = uploaded;
      localPreview.value = null;
      return null;
    } on ApiException catch (exception) {
      localPreview.value = null;
      return exception.message;
    } catch (_) {
      localPreview.value = null;
      return '头像上传失败，请稍后重试';
    } finally {
      uploadingAvatar.value = false;
    }
  }

  static String _normalizeFilename(String originalName) {
    final dotIndex = originalName.lastIndexOf('.');
    var extension = dotIndex >= 0
        ? originalName.substring(dotIndex + 1).toLowerCase()
        : '';
    if (!allowedExtensions.contains(extension)) {
      extension = 'jpg';
    }
    return 'avatar.$extension';
  }

  /// 保存资料；成功返回 null，否则返回错误信息。
  Future<String?> save() async {
    if (saving.value) {
      return null;
    }
    if (uploadingAvatar.value) {
      return '头像正在上传，请稍候再保存';
    }
    final current = app.user.value;
    if (current == null) {
      return '登录已过期，请重新登录';
    }

    final nickName = nickNameController.text.trim();
    final phone = phoneController.text.trim();
    final realName = realNameController.text.trim();
    final address = addressController.text.trim();

    if (nickName.isEmpty) {
      return '请输入昵称';
    }
    final phoneError = Validators.phone(phone);
    if (phoneError != null) {
      return phoneError;
    }

    saving.value = true;
    try {
      final updated = current.copyWith(
        nickName: nickName,
        phone: phone,
        realName: realName,
        address: address,
        avatar: avatarFilename.value,
      );
      await app.updateProfile(updated);
      return null;
    } on ApiException catch (exception) {
      return exception.message;
    } catch (_) {
      return '保存资料失败，请稍后重试';
    } finally {
      saving.value = false;
    }
  }
}
