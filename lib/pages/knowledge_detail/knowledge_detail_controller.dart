import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/api/api_exception.dart';
import '../../backend/app_state.dart';
import '../../backend/models/discuss.dart';
import '../../backend/models/knowledge.dart';

/// 知识详情页控制器：加载文章与评论、发表评论。
class KnowledgeDetailController extends GetxController {
  KnowledgeDetailController(this.app, this.knowledgeId);

  final AppState app;
  final int knowledgeId;

  final loading = true.obs;
  final error = RxnString();
  final knowledge = Rxn<Knowledge>();
  final comments = <Discuss>[].obs;
  final sending = false.obs;
  final commentController = TextEditingController();

  @override
  void onClose() {
    commentController.dispose();
    super.onClose();
  }

  /// 同时加载文章详情与评论列表。
  Future<void> load({bool showLoading = true}) async {
    if (showLoading) {
      loading.value = true;
    }
    error.value = null;
    try {
      final results = await Future.wait<dynamic>([
        app.knowledgeService.fetchDetail(knowledgeId),
        app.knowledgeService.fetchComments(knowledgeId),
      ]);
      knowledge.value = results[0] as Knowledge;
      comments.assignAll(results[1] as List<Discuss>);
    } on ApiException catch (exception) {
      error.value = exception.message;
    } catch (_) {
      error.value = '加载文章详情失败，请重试';
    } finally {
      loading.value = false;
    }
  }

  /// 发表评论并刷新评论列表；成功返回 null，否则返回错误信息。
  Future<String?> addComment() async {
    if (sending.value) {
      return null;
    }
    final content = commentController.text.trim();
    if (content.isEmpty) {
      return '请输入评论内容';
    }
    if (content.length > 200) {
      return '评论内容不能超过 200 字';
    }

    sending.value = true;
    try {
      await app.knowledgeService.addComment(
        knowledgeId: knowledgeId,
        content: content,
      );
      commentController.clear();
      final latest = await app.knowledgeService.fetchComments(knowledgeId);
      comments.assignAll(latest);
      return null;
    } on ApiException catch (exception) {
      return exception.message;
    } catch (_) {
      return '评论发送失败，请稍后重试';
    } finally {
      sending.value = false;
    }
  }
}
