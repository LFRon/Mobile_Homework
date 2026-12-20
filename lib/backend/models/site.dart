import 'json_utils.dart';

/// 种植场地（对应后端 Site 实体）。
class Site {
  const Site({
    this.id,
    this.userName,
    required this.siteName,
    required this.type,
    this.iotDeviceId = '',
    required this.address,
    required this.crops,
  });

  final int? id;
  final String? userName;
  final String siteName;
  final String type;
  final String iotDeviceId;
  final String address;
  final String crops;

  factory Site.fromJson(Map<String, dynamic> json) {
    return Site(
      id: jsonIntOrNull(json['id']),
      userName: jsonString(json['userName']),
      siteName: jsonString(json['siteName']),
      type: jsonString(json['type']),
      iotDeviceId: jsonString(json['iotDeviceId']),
      address: jsonString(json['address']),
      crops: jsonString(json['crops']),
    );
  }

  /// 新增地块请求体：userName 由后端从登录态写入。
  Map<String, dynamic> toCreateJson() {
    return <String, dynamic>{
      'siteName': siteName,
      'type': type,
      'iotDeviceId': iotDeviceId,
      'address': address,
      'crops': crops,
    };
  }

  /// 修改地块请求体：后端按 id 选择性更新。
  Map<String, dynamic> toUpdateJson() {
    final name = (userName ?? '').trim();
    return <String, dynamic>{
      'id': id,
      if (name.isNotEmpty) 'userName': name,
      'siteName': siteName,
      'type': type,
      'iotDeviceId': iotDeviceId,
      'address': address,
      'crops': crops,
    };
  }
}
