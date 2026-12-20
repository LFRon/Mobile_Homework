import 'json_utils.dart';

/// 知识文章下的评论（对应后端 Discuss 实体）。
class Discuss {
  const Discuss({
    this.discussId,
    this.knowledgeId,
    this.ownName = '',
    this.content = '',
    this.createTime,
  });

  final int? discussId;
  final int? knowledgeId;
  final String ownName;
  final String content;
  final DateTime? createTime;

  factory Discuss.fromJson(Map<String, dynamic> json) {
    return Discuss(
      discussId: jsonIntOrNull(json['discussId']),
      knowledgeId: jsonIntOrNull(json['knowledgeId']),
      ownName: jsonString(json['ownName']),
      content: jsonString(json['content']),
      createTime: jsonDate(json['createTime']),
    );
  }
}
