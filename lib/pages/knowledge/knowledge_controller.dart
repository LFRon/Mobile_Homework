import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

import '../../backend/api/api_exception.dart';
import '../../backend/app_state.dart';
import '../../backend/models/knowledge.dart';

/// 农技知识列表页控制器：分页加载、标题搜索与下拉刷新。
class KnowledgeController extends GetxController {
  KnowledgeController(this.app);

  final AppState app;

  static const int firstPage = 1;

  final articles = <Knowledge>[].obs;
  final loading = false.obs;
  final loadingMore = false.obs;
  final error = RxnString();
  final moreError = RxnString();

  /// 当前列表对应的搜索词（空字符串表示全部文章）。
  final activeQuery = ''.obs;

  final searchController = TextEditingController();
  final scrollController = ScrollController();

  int _pageNum = 0;
  int _pages = 0;
  bool _loadedOnce = false;

  bool get hasMore => _pageNum > 0 && _pageNum < _pages;

  @override
  void onClose() {
    searchController.dispose();
    scrollController.dispose();
    super.onClose();
  }

  /// 首次进入时加载；已有数据时不重复请求。
  Future<void> ensureLoaded() async {
    if (_loadedOnce) {
      return;
    }
    await reload();
  }

  /// 从第一页重新加载（搜索、下拉刷新、重试共用）。
  Future<void> reload() async {
    if (loading.value) {
      return;
    }
    loading.value = true;
    error.value = null;
    moreError.value = null;
    final keyword = searchController.text.trim();
    try {
      final result = await app.knowledgeService.fetchPage(
        pageNum: firstPage,
        keys: keyword,
      );
      articles.assignAll(result.items);
      _pageNum = firstPage;
      _pages = result.pages > 0 ? result.pages : (result.items.isEmpty ? 0 : 1);
      activeQuery.value = keyword;
      _loadedOnce = true;
    } on ApiException catch (exception) {
      error.value = exception.message;
    } catch (_) {
      error.value = '加载知识文章失败，请检查网络后重试';
    } finally {
      loading.value = false;
    }
  }

  /// 提交搜索框内容，按标题关键词重新加载。
  Future<void> search() {
    return reload();
  }

  /// 清空搜索条件并恢复全部文章。
  Future<void> clearSearch() {
    searchController.clear();
    return reload();
  }

  /// 加载下一页并追加到列表。
  Future<void> loadMore() async {
    if (loading.value || loadingMore.value || !hasMore) {
      return;
    }
    loadingMore.value = true;
    moreError.value = null;
    final nextPage = _pageNum + 1;
    try {
      final result = await app.knowledgeService.fetchPage(
        pageNum: nextPage,
        keys: activeQuery.value,
      );
      articles.addAll(result.items);
      _pageNum = nextPage;
      _pages = result.pages;
    } on ApiException catch (exception) {
      moreError.value = exception.message;
    } catch (_) {
      moreError.value = '加载更多失败，请重试';
    } finally {
      loadingMore.value = false;
    }
  }
}
