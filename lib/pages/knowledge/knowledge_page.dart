import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import 'knowledge_controller.dart';
import 'widgets/knowledge_list_view.dart';
import 'widgets/knowledge_search_field.dart';

/// 农技知识页（Tab）：搜索 + 文章列表 + 分页加载。
class KnowledgePage extends StatefulWidget {
  const KnowledgePage({super.key});

  @override
  State<KnowledgePage> createState() => _KnowledgePageState();
}

class _KnowledgePageState extends State<KnowledgePage> {
  late final KnowledgeController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<KnowledgeController>();
    _controller.ensureLoaded();
  }

  void _openArticle(int knowledgeId) {
    Navigator.of(
      context,
    ).pushNamed(AppRoutes.knowledgeDetail, arguments: knowledgeId);
  }

  Future<void> _submitSearch(String value) async {
    FocusScope.of(context).unfocus();
    await _controller.search();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('农技知识'),
        actions: [
          IconButton(
            tooltip: '刷新',
            onPressed: _controller.reload,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
            child: KnowledgeSearchField(
              textController: _controller.searchController,
              onSubmitted: _submitSearch,
              onClear: _controller.clearSearch,
            ),
          ),
          Expanded(
            child: KnowledgeListView(
              controller: _controller,
              onOpenArticle: _openArticle,
            ),
          ),
        ],
      ),
    );
  }
}
