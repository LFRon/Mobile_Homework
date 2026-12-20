import 'json_utils.dart';

/// 地址簿条目（对应后端 Address 实体）。
class Address {
  const Address({
    this.id,
    this.ownName,
    required this.consignee,
    required this.phone,
    required this.addressDetail,
    this.isDefault = false,
  });

  final int? id;
  final String? ownName;
  final String consignee;
  final String phone;
  final String addressDetail;
  final bool isDefault;

  factory Address.fromJson(Map<String, dynamic> json) {
    return Address(
      id: jsonIntOrNull(json['id']),
      ownName: jsonString(json['ownName']),
      consignee: jsonString(json['consignee']),
      phone: jsonString(json['phone']),
      addressDetail: jsonString(json['addressDetail']),
      isDefault: jsonBool(json['isDefault']),
    );
  }

  Address copyWith({
    int? id,
    String? ownName,
    String? consignee,
    String? phone,
    String? addressDetail,
    bool? isDefault,
  }) {
    return Address(
      id: id ?? this.id,
      ownName: ownName ?? this.ownName,
      consignee: consignee ?? this.consignee,
      phone: phone ?? this.phone,
      addressDetail: addressDetail ?? this.addressDetail,
      isDefault: isDefault ?? this.isDefault,
    );
  }

  /// 新增地址请求体：ownName 由后端从登录态获取，isDefault 必须显式传入。
  Map<String, dynamic> toCreateJson() {
    return <String, dynamic>{
      'consignee': consignee,
      'phone': phone,
      'addressDetail': addressDetail,
      'isDefault': isDefault,
    };
  }

  /// 修改地址请求体：后端按整行更新，需要携带 ownName 与 isDefault。
  Map<String, dynamic> toUpdateJson() {
    return <String, dynamic>{
      'id': id,
      'ownName': ownName ?? '',
      'consignee': consignee,
      'phone': phone,
      'addressDetail': addressDetail,
      'isDefault': isDefault,
    };
  }

  /// 设为默认地址请求体（POST /address/defaultAddressInfoUpdate）。
  Map<String, dynamic> toSetDefaultJson() {
    return toUpdateJson()..['isDefault'] = true;
  }
}
