import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/app_state.dart';
import '../../widgets/app_snack_bar.dart';
import '../../widgets/error_view.dart';
import '../../widgets/loading_view.dart';
import 'knowledge_detail_controller.dart';
import 'widgets/article_content.dart';
import 'widgets/article_header.dart';
import 'widgets/article_image.dart';
import 'widgets/comment_input_bar.dart';
import 'widgets/comment_section_header.dart';
import 'widgets/comment_tile.dart';

/// 知识详情页：文章内容、配图、评论列表与评论输入栏。
class KnowledgeDetailPage extends StatefulWidget {
  const KnowledgeDetailPage({super.key, required this.knowledgeId});

  final int knowledgeId;

  @override
  State<KnowledgeDetailPage> createState() => _KnowledgeDetailPageState();
}

class _KnowledgeDetailPageState extends State<KnowledgeDetailPage> {
  late final String _tag;
  late final KnowledgeDetailController _controller;

  @override
  void initState() {
    super.initState();
    _tag = 'knowledge_detail_${identityHashCode(this)}';
    _controller = Get.put<KnowledgeDetailController>(
      KnowledgeDetailController(Get.find<AppState>(), widget.knowledgeId),
      tag: _tag,
    );
    _controller.load();
  }

  @override
  void dispose() {
    Get.delete<KnowledgeDetailController>(tag: _tag, force: true);
    super.dispose();
  }

  Future<void> _send() async {
    final error = await _controller.addComment();
    if (!mounted) {
      return;
    }
    if (error != null) {
      showAppMessage(context, error, isError: true);
      return;
    }
    FocusScope.of(context).unfocus();
    showAppMessage(context, '评论已发表');
  }

  @override
  Widget build(BuildContext context) {
    final app = Get.find<AppState>();
    return Scaffold(
      appBar: AppBar(title: const Text('知识详情')),
      body: Obx(() {
        final loading = _controller.loading.value;
        final error = _controller.error.value;
        final knowledge = _controller.knowledge.value;

        if (loading && knowledge == null) {
          return const LoadingView(message: '正在加载文章…');
        }
        if (knowledge == null) {
          return ErrorView(
            message: error ?? '文章不存在或已被删除',
            onRetry: _controller.load,
          );
        }

        final comments = _controller.comments;
        final imageUrl = app.fileUrl(knowledge.picPath);

        return Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: () => _controller.load(showLoading: false),
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ArticleHeader(knowledge: knowledge),
                      if (knowledge.picPath.trim().isNotEmpty)
                        ArticleImage(url: imageUrl),
                      const SizedBox(height: 16),
                      ArticleContent(content: knowledge.content),
                      const SizedBox(height: 24),
                      CommentSectionHeader(count: comments.length),
                      const SizedBox(height: 12),
                      if (comments.isEmpty)
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 24),
                          child: Center(
                            child: Text(
                              '还没有评论，来说两句吧',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onSurfaceVariant,
                                  ),
                            ),
                          ),
                        )
                      else
                        for (final discuss in comments)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 12),
                            child: CommentTile(discuss: discuss),
                          ),
                    ],
                  ),
                ),
              ),
            ),
            CommentInputBar(controller: _controller, onSend: _send),
          ],
        );
      }),
    );
  }
}
