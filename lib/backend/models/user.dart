import 'json_utils.dart';

/// 用户信息（对应后端 User 实体）。
class User {
  const User({
    required this.userName,
    required this.nickName,
    this.realName,
    this.phone,
    this.identityNum,
    this.address,
    this.role,
    this.avatar,
    this.integral = 0,
    this.credit = 0,
  });

  final String userName;
  final String nickName;
  final String? realName;
  final String? phone;
  final String? identityNum;
  final String? address;
  final String? role;
  final String? avatar;
  final int integral;
  final int credit;

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      userName: jsonString(json['userName']),
      nickName: jsonString(json['nickName']),
      realName: jsonString(json['realName']),
      phone: jsonString(json['phone']),
      identityNum: jsonString(json['identityNum']),
      address: jsonString(json['address']),
      role: jsonString(json['role']),
      avatar: jsonString(json['avatar']),
      integral: jsonInt(json['integral']),
      credit: jsonInt(json['credit']),
    );
  }

  /// 界面展示名：优先昵称，其次账号。
  String get displayName => nickName.trim().isNotEmpty ? nickName.trim() : userName;

  String get roleLabel => switch (role) {
    'expert' => '专家',
    'admin' => '管理员',
    'user' => '农户',
    _ => (role ?? '').trim(),
  };

  User copyWith({
    String? nickName,
    String? realName,
    String? phone,
    String? address,
    String? avatar,
  }) {
    return User(
      userName: userName,
      nickName: nickName ?? this.nickName,
      realName: realName ?? this.realName,
      phone: phone ?? this.phone,
      identityNum: identityNum,
      address: address ?? this.address,
      role: role,
      avatar: avatar ?? this.avatar,
      integral: integral,
      credit: credit,
    );
  }

  /// 注册请求体（POST /user/add）。
  Map<String, dynamic> toRegisterJson(String password) {
    return <String, dynamic>{
      'userName': userName,
      'password': password,
      'nickName': nickName,
      if (realName != null && realName!.trim().isNotEmpty)
        'realName': realName!.trim(),
      if (phone != null && phone!.trim().isNotEmpty) 'phone': phone!.trim(),
      if (identityNum != null && identityNum!.trim().isNotEmpty)
        'identityNum': identityNum!.trim(),
    };
  }

  /// 修改资料请求体（POST /user/loginUpdateByUsername）。
  ///
  /// 后端对字段有校验，因此带上当前完整有效字段，再覆盖修改项。
  Map<String, dynamic> toUpdateJson() {
    final idNumber = (identityNum ?? '').trim();
    final data = <String, dynamic>{
      'userName': userName,
      'nickName': nickName.trim(),
      'phone': (phone ?? '').trim(),
      'avatar': (avatar ?? '').trim(),
      'realName': (realName ?? '').trim(),
      'address': (address ?? '').trim(),
    };
    if (idNumber.isNotEmpty) {
      data['identityNum'] = idNumber;
    }
    return data;
  }
}
