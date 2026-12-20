/// 界面格式化辅助函数。
String formatDate(DateTime? value) {
  if (value == null) {
    return '';
  }
  final year = value.year.toString().padLeft(4, '0');
  final month = value.month.toString().padLeft(2, '0');
  final day = value.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

String formatDateTime(DateTime? value) {
  if (value == null) {
    return '';
  }
  final hour = value.hour.toString().padLeft(2, '0');
  final minute = value.minute.toString().padLeft(2, '0');
  return '${formatDate(value)} $hour:$minute';
}

/// 知识作者展示名：把系统账号映射为更友好的角色名。
String displayAuthorName(String ownName) {
  final name = ownName.trim();
  return switch (name) {
    '' => '匿名',
    'expert' => '农技专家',
    'admin' => '管理员',
    _ => name,
  };
}

/// 生成用户头像占位文字（取名字首字符）。
String avatarInitial(String? name) {
  final text = (name ?? '').trim();
  if (text.isEmpty) {
    return '农';
  }
  return String.fromCharCode(text.runes.first).toUpperCase();
}
