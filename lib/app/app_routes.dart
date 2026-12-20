/// 应用路由名称与参数类型。
class AppRoutes {
  const AppRoutes._();

  static const String register = '/register';
  static const String siteForm = '/site-form';
  static const String knowledgeDetail = '/knowledge-detail';
  static const String profileEdit = '/profile-edit';
  static const String addressList = '/address-list';
  static const String addressForm = '/address-form';
}

/// 地址列表页路由参数。
class AddressListArgs {
  const AddressListArgs({this.selectMode = false});

  /// true 表示选择地址模式（由地块表单进入）。
  final bool selectMode;
}
