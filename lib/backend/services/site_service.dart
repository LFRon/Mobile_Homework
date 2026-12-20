import '../api/api_client.dart';
import '../models/json_utils.dart';
import '../models/site.dart';

/// 种植场地模块接口：我的地块增删改查。
class SiteService {
  const SiteService(this._client);

  final ApiClient _client;

  Future<List<Site>> fetchAll() async {
    final data = await _client.get('/site/list');
    return jsonMapList(data).map(Site.fromJson).toList();
  }

  Future<void> add(Site site) async {
    await _client.post('/site/insert', body: site.toCreateJson());
  }

  Future<void> update(Site site) async {
    await _client.put('/site/update', body: site.toUpdateJson());
  }

  Future<void> delete(int id) async {
    await _client.delete('/site/delete/$id');
  }
}
