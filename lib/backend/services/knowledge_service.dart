import '../api/api_client.dart';
import '../models/discuss.dart';
import '../models/json_utils.dart';
import '../models/knowledge.dart';
import '../models/page_result.dart';

/// 知识模块接口：文章分页、搜索、详情与评论。
class KnowledgeService {
  const KnowledgeService(this._client);

  final ApiClient _client;

  /// 分页或按标题搜索文章。
  ///
  /// [keys] 为空时请求全部文章；否则按标题关键词搜索（后端仅匹配标题）。
  Future<PageResult<Knowledge>> fetchPage({
    required int pageNum,
    String keys = '',
  }) async {
    final keyword = keys.trim();
    final path = keyword.isEmpty
        ? '/knowledge/$pageNum'
        : '/knowledge/${Uri.encodeComponent(keyword)}/$pageNum';
    final data = await _client.get(path, auth: false);
    return PageResult.fromJson(jsonMap(data), Knowledge.fromJson);
  }

  Future<Knowledge> fetchDetail(int knowledgeId) async {
    final data = await _client.get('/knowledge/selectById/$knowledgeId', auth: false);
    return Knowledge.fromJson(jsonMap(data));
  }

  Future<List<Discuss>> fetchComments(int knowledgeId) async {
    final data = await _client.get(
      '/knowledge/selectByKnowledge/$knowledgeId',
      auth: false,
    );
    return jsonMapList(data).map(Discuss.fromJson).toList();
  }

  /// 以当前登录用户身份发表评论。
  Future<void> addComment({
    required int knowledgeId,
    required String content,
  }) async {
    final encoded = Uri.encodeComponent(content.trim());
    await _client.post('/knowledge/addByKnowledge/$knowledgeId/$encoded');
  }
}
