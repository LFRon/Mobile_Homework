import 'json_utils.dart';

/// 后端 PageHelper 分页结果（data 中的 list/total/pages 等字段）。
class PageResult<T> {
  const PageResult({
    required this.items,
    required this.total,
    required this.pages,
    required this.pageNum,
    required this.pageSize,
  });

  final List<T> items;
  final int total;
  final int pages;
  final int pageNum;
  final int pageSize;

  bool get hasMore => pageNum < pages;

  factory PageResult.fromJson(
    Map<String, dynamic> json,
    T Function(Map<String, dynamic> json) itemParser,
  ) {
    final items = jsonMapList(json['list']).map(itemParser).toList();
    return PageResult(
      items: items,
      total: jsonInt(json['total']),
      pages: jsonInt(json['pages']),
      pageNum: jsonInt(json['pageNum']),
      pageSize: jsonInt(json['pageSize']),
    );
  }
}
