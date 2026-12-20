import '../api/api_client.dart';

/// 文件上传接口：头像上传。
class FileService {
  const FileService(this._client);

  final ApiClient _client;

  /// 上传头像，返回后端生成的文件名（如 `uuid.jpg`）。
  Future<String> uploadAvatar({
    required List<int> bytes,
    required String filename,
  }) async {
    final data = await _client.uploadFile(
      '/file/upload/avatar',
      bytes: bytes,
      filename: filename,
      field: 'file',
    );
    final uploaded = data.trim();
    if (uploaded.isEmpty) {
      return '';
    }
    return uploaded;
  }
}
