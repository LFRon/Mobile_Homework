import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/app_dimens.dart';
import '../../../widgets/empty_view.dart';
import '../../../widgets/error_view.dart';
import '../../../widgets/inline_error_banner.dart';
import '../../../widgets/loading_view.dart';
import '../knowledge_controller.dart';
import 'knowledge_article_card.dart';
import 'knowledge_load_more_footer.dart';

/// 知识列表主体：加载态 / 错误态 / 空态 / 列表与分页底部。
class KnowledgeListView extends StatelessWidget {
  const KnowledgeListView({
    super.key,
    required this.controller,
    required this.onOpenArticle,
  });

  final KnowledgeController controller;
  final ValueChanged<int> onOpenArticle;

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      final articles = controller.articles;
      final loading = controller.loading.value;
      final error = controller.error.value;

      if (loading && articles.isEmpty) {
        return const LoadingView(message: '正在加载知识文章…');
      }
      if (error != null && articles.isEmpty) {
        return ErrorView(message: error, onRetry: controller.reload);
      }
      if (articles.isEmpty) {
        final query = controller.activeQuery.value;
        return RefreshIndicator(
          onRefresh: controller.reload,
          child: LayoutBuilder(
            builder: (context, constraints) => ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              children: [
                SizedBox(
                  height: constraints.maxHeight,
                  child: EmptyView(
                    icon: Icons.menu_book_outlined,
                    title: query.isEmpty ? '暂无知识文章' : '没有找到相关文章',
                    message: query.isEmpty
                        ? '稍后再来看看吧'
                        : '没有标题包含“$query”的文章，换个关键词试试',
                  ),
                ),
              ],
            ),
          ),
        );
      }

      return RefreshIndicator(
        onRefresh: controller.reload,
        child: ListView(
          controller: controller.scrollController,
          padding: AppDimens.tabPagePadding(context, top: 4),
          children: [
            if (error != null) ...[
              InlineErrorBanner(message: error, onRetry: controller.reload),
              const SizedBox(height: 12),
            ],
            for (final article in articles)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: KnowledgeArticleCard(
                  knowledge: article,
                  onTap: () => onOpenArticle(article.knowledgeId),
                ),
              ),
            KnowledgeLoadMoreFooter(
              loadingMore: controller.loadingMore.value,
              hasMore: controller.hasMore,
              error: controller.moreError.value,
              onLoadMore: controller.loadMore,
            ),
          ],
        ),
      );
    });
  }
}
