import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:lfron_mobilework/backend/api/api_client.dart';
import 'package:lfron_mobilework/backend/api/api_exception.dart';
import 'package:lfron_mobilework/backend/config/backend_config.dart';
import 'package:lfron_mobilework/backend/models/address.dart';
import 'package:lfron_mobilework/backend/models/knowledge.dart';
import 'package:lfron_mobilework/backend/models/page_result.dart';
import 'package:lfron_mobilework/backend/models/user.dart';
import 'package:lfron_mobilework/backend/services/knowledge_service.dart';
import 'package:lfron_mobilework/backend/services/user_service.dart';
import 'package:lfron_mobilework/utils/validators.dart';


http.Response _jsonResponse(Map<String, dynamic> body, {int statusCode = 200}) {
  return http.Response.bytes(
    utf8.encode(jsonEncode(body)),
    statusCode,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

void main() {
  group('BackendConfig', () {
    test('规范化服务器地址', () {
      expect(BackendConfig.normalizeBaseUrl('192.168.1.8:9090/'), 'http://192.168.1.8:9090');
      expect(BackendConfig.normalizeBaseUrl('http://10.0.2.2:9090///'), 'http://10.0.2.2:9090');
      expect(BackendConfig.normalizeBaseUrl('  '), BackendConfig.defaultBaseUrl);
    });

    test('拼接文件地址', () {
      expect(BackendConfig.fileUrl('http://h:9090', 'a.jpg'), 'http://h:9090/file/a.jpg');
      expect(BackendConfig.fileUrl('http://h:9090', ''), '');
      expect(BackendConfig.fileUrl('http://h:9090', 'https://x/y.png'), 'https://x/y.png');
    });
  });

  group('模型解析', () {
    test('User 解析与资料更新请求体', () {
      final user = User.fromJson({
        'userName': 'lisi',
        'nickName': '李思',
        'phone': '15623652365',
        'identityNum': '371323199601062719',
        'role': 'user',
        'avatar': 'a.png',
      });
      expect(user.displayName, '李思');
      expect(user.roleLabel, '农户');
      final payload = user.toUpdateJson();
      expect(payload['userName'], 'lisi');
      expect(payload['identityNum'], '371323199601062719');
      expect(payload['avatar'], 'a.png');
    });

    test('Address 解析与请求体', () {
      final address = Address.fromJson({
        'id': 9,
        'ownName': 'lisi',
        'consignee': '张三',
        'phone': '13800138000',
        'addressDetail': '青岛市城阳区',
        'isDefault': 1,
      });
      expect(address.isDefault, isTrue);
      expect(address.toCreateJson()['isDefault'], isTrue);
      expect(address.toCreateJson().containsKey('ownName'), isFalse);
      expect(address.toUpdateJson()['ownName'], 'lisi');
      expect(address.toSetDefaultJson()['isDefault'], isTrue);
    });

    test('PageResult 解析 PageHelper 结构', () {
      final page = PageResult.fromJson({
        'pageNum': 1,
        'pageSize': 30,
        'total': 8,
        'pages': 1,
        'list': [
          {
            'knowledgeId': 23,
            'title': '玉米种植过程详解',
            'content': '玉米',
            'picPath': 'a.png',
            'ownName': 'expert',
            'createTime': '09:31:37',
            'updateTime': '2021-08-30 09:31:37',
          },
        ],
      }, Knowledge.fromJson);
      expect(page.items.single.title, '玉米种植过程详解');
      expect(page.total, 8);
      expect(page.hasMore, isFalse);
      expect(page.items.single.updateTime, DateTime(2021, 8, 30, 9, 31, 37));
    });
  });

  group('校验规则与后端一致', () {
    test('注册字段校验', () {
      expect(Validators.userName('nonghu01'), isNull);
      expect(Validators.userName('1abc'), isNotNull);
      expect(Validators.password('farm123456'), isNull);
      expect(Validators.password('123456'), isNotNull);
      expect(Validators.phone('13800138000'), isNull);
      expect(Validators.phone('16800138000'), isNotNull);
      expect(Validators.consignee('李四'), isNull);
      expect(Validators.consignee('李'), isNotNull);
      expect(Validators.addressDetail('青岛市城阳区'), isNull);
    });
  });

  group('ApiClient', () {
    ApiClient buildClient(MockClient mock, {String? token}) {
      return ApiClient(
        httpClient: mock,
        baseUrlProvider: () => 'http://localhost:9090',
        tokenProvider: () => token,
      );
    }

    test('登录接口使用精确 Content-Type 并返回 token', () async {
      final mock = MockClient((request) async {
        expect(request.method, 'POST');
        expect(request.url.toString(), 'http://localhost:9090/user/login');
        expect(request.headers['content-type'], 'application/json');
        final body = jsonDecode(utf8.decode(request.bodyBytes)) as Map;
        expect(body['username'], 'lisi');
        return _jsonResponse({'flag': true, 'code': 20000, 'message': '登陆成功', 'data': 'jwt-token'});
      });

      final service = UserService(buildClient(mock));
      final token = await service.login(username: 'lisi', password: 'qst123456');
      expect(token, 'jwt-token');
    });

    test('需要登录的接口携带原始 Authorization 头', () async {
      final mock = MockClient((request) async {
        expect(request.headers['authorization'], 'jwt-token');
        return _jsonResponse({
            'flag': true,
            'code': 20000,
            'message': '查询成功',
            'data': [],
          });
      });
      final client = buildClient(mock, token: 'jwt-token');
      final data = await client.get('/site/list');
      expect(data, isEmpty);
    });

    test('业务失败抛出 ApiException 并保留后端信息', () async {
      final mock = MockClient((request) async {
        return _jsonResponse({'flag': false, 'code': 20001, 'message': '设备码错误，请检查设备码'});
      });
      final client = buildClient(mock);
      await expectLater(
        client.post('/site/insert', body: {'siteName': 'x'}),
        throwsA(
          isA<ApiException>().having((e) => e.message, 'message', '设备码错误，请检查设备码'),
        ),
      );
    });

    test('未登录响应触发 onUnauthorized 回调', () async {
      var called = false;
      final mock = MockClient((request) async {
        return _jsonResponse({'flag': false, 'code': 20001, 'message': '您未登录，请先登录'});
      });
      final client = buildClient(mock)..onUnauthorized = () => called = true;
      await expectLater(
        client.get('/site/list'),
        throwsA(isA<ApiException>().having((e) => e.isUnauthorized, 'unauthorized', isTrue)),
      );
      expect(called, isTrue);
    });


    test('兼容直接返回 JSON 数组的接口（GET /site/list）', () async {
      final mock = MockClient((request) async {
        expect(request.url.path, '/site/list');
        expect(request.headers['authorization'], 'jwt-token');
        return http.Response.bytes(
          utf8.encode(jsonEncode([
            {
              'id': 9,
              'userName': 'lisi',
              'siteName': '数智农业场景监测',
              'type': '露天种植',
              'iotDeviceId': '88886666',
              'address': '山东省青岛市青岛绿色果园',
              'crops': '大蒜',
            },
          ])),
          200,
          headers: {'content-type': 'application/json'},
        );
      });
      final client = buildClient(mock, token: 'jwt-token');
      final data = await client.get('/site/list');
      expect(data, isA<List<dynamic>>());
      expect((data as List).single['siteName'], '数智农业场景监测');
    });

    test('知识搜索对中文关键词进行 URL 编码', () async {
      late Uri requested;
      final mock = MockClient((request) async {
        requested = request.url;
        return _jsonResponse({
            'flag': true,
            'code': 20000,
            'message': '查询成功',
            'data': {'pageNum': 1, 'pages': 1, 'total': 0, 'list': []},
          });
      });
      final service = KnowledgeService(buildClient(mock));
      await service.fetchPage(pageNum: 1, keys: '西瓜');
      expect(requested.path, '/knowledge/${Uri.encodeComponent('西瓜')}/1');
    });
  });
}
