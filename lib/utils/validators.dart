/// 与后端实体校验规则保持一致的表单校验函数。
class Validators {
  const Validators._();

  static final RegExp _userName = RegExp(r'^[a-zA-Z][A-Za-z0-9]{2,9}$');
  static final RegExp _password = RegExp(r'^[a-zA-Z][a-zA-Z0-9_]{5,17}$');
  static final RegExp _phone = RegExp(r'^1[34578][0-9]{9}$');

  /// 账号：字母开头，长度 3-10，只含英文字符、数字。
  static String? userName(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return '请输入账号';
    }
    if (!_userName.hasMatch(text)) {
      return '账号需以字母开头，3-10 位字母或数字';
    }
    return null;
  }

  /// 密码：字母开头，长度 6-18，只含英文字符、数字和下划线。
  static String? password(String? value) {
    final text = (value ?? '');
    if (text.isEmpty) {
      return '请输入密码';
    }
    if (!_password.hasMatch(text)) {
      return '密码需以字母开头，6-18 位字母、数字或下划线';
    }
    return null;
  }

  /// 手机号：后端规则为 13/14/15/17/18 开头 11 位。
  static String? phone(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return '请输入手机号';
    }
    if (!_phone.hasMatch(text)) {
      return '请输入正确的手机号（13/14/15/17/18 开头 11 位）';
    }
    return null;
  }

  /// 收货人：2-10 个字。
  static String? consignee(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return '请输入收货人姓名';
    }
    if (text.length < 2 || text.length > 10) {
      return '收货人长度需在 2-10 个字之间';
    }
    return null;
  }

  /// 地址详情：2-40 个字（后端字段校验上限 40）。
  static String? addressDetail(String? value) {
    final text = (value ?? '').trim();
    if (text.isEmpty) {
      return '请输入详细地址';
    }
    if (text.length < 2 || text.length > 40) {
      return '详细地址长度需在 2-40 个字之间';
    }
    return null;
  }
}
