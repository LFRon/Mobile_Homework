import 'json_utils.dart';

/// 农技知识文章（对应后端 Knowledge 实体）。
class Knowledge {
  const Knowledge({
    required this.knowledgeId,
    required this.title,
    required this.content,
    this.picPath = '',
    this.ownName = '',
    this.createTime,
    this.updateTime,
  });

  final int knowledgeId;
  final String title;
  final String content;
  final String picPath;
  final String ownName;
  final DateTime? createTime;
  final DateTime? updateTime;

  factory Knowledge.fromJson(Map<String, dynamic> json) {
    return Knowledge(
      knowledgeId: jsonInt(json['knowledgeId']),
      title: jsonString(json['title']),
      content: jsonString(json['content']),
      picPath: jsonString(json['picPath']),
      ownName: jsonString(json['ownName']),
      createTime: jsonDate(json['createTime']),
      updateTime: jsonDate(json['updateTime']),
    );
  }

  /// 列表/详情展示用时间：优先更新时间。
  DateTime? get displayTime => updateTime ?? createTime;
}
