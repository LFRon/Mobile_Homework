import '../api/api_client.dart';
import '../models/address.dart';
import '../models/json_utils.dart';

/// 地址模块接口：地址簿增删改查与设为默认。
class AddressService {
  const AddressService(this._client);

  final ApiClient _client;

  Future<List<Address>> fetchAll() async {
    final data = await _client.get('/address/selectByOwnName');
    return jsonMapList(data).map(Address.fromJson).toList();
  }

  Future<Address?> fetchDefault() async {
    final data = await _client.get('/address/selectDefaultByOwnName');
    if (data is Map) {
      return Address.fromJson(Map<String, dynamic>.from(data));
    }
    return null;
  }

  Future<void> add(Address address) async {
    await _client.post('/address/add', body: address.toCreateJson());
  }

  Future<void> update(Address address) async {
    await _client.post(
      '/address/update/${address.id}',
      body: address.toUpdateJson(),
    );
  }

  Future<void> delete(int id) async {
    await _client.delete('/address/delete/$id');
  }

  Future<void> setDefault(Address address) async {
    await _client.post(
      '/address/defaultAddressInfoUpdate',
      body: address.toSetDefaultJson(),
    );
  }
}
