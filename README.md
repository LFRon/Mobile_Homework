# 农场助手（lfron_mobilework）

基于 Flutter + 教师提供的“融晓通”后端实现的**农场种植管理与农技知识** App，仅使用 5 个后端模块：

- 用户模块：登录、注册、个人资料、修改资料
- 文件上传模块：头像上传
- 地址模块：地址簿增删改查、设为默认
- 种植场地模块：我的地块增删改查
- 知识模块：文章分页、标题搜索、详情、评论列表、发表评论

## 运行前准备

1. 启动后端（JDK 17+，已导入 `rongxiaotong.sql`）：

   ```bash
   java -jar RongXiaoTong-1.0-SNAPSHOT.jar --spring.datasource.password=你的MySQL密码
   ```

2. 确认电脑与手机在同一局域网，并放行 9090 端口。
3. 安装并运行 App：

   ```bash
   flutter pub get
   flutter run
   ```

4. 登录页点击「服务器设置」填写后端地址（会自动保存）：
   - Android 模拟器：`http://10.0.2.2:9090`（默认值）
   - 真机：`http://电脑局域网IP:9090`，例如 `http://192.168.1.5:9090`
   - 也可以在编译时指定：`flutter run --dart-define=API_BASE_URL=http://192.168.1.5:9090`

## 演示账号

| 账号 | 密码 | 说明 |
|---|---|---|
| `lisi` | `qst123456` | 种子数据中有 2 块种植场地，推荐演示 |
| `zhangsan` | `qst123456` | 普通农户 |
| `expert` | `qst123456` | 专家（知识文章作者） |

> 登录页提供「填入演示账号」按钮；也可以注册新账号后自动登录。

## 目录结构（高模块化）

```
lib/
  main.dart                 入口：恢复会话 → 注入控制器 → 启动应用
  app/                      应用壳：主题、路由表、登录态入口、依赖注入
  backend/                  后端对接层（与 UI 完全分离）
    api/                    ApiClient：URL/Token/Result 统一处理
    config/                 服务器地址默认值与规范化
    models/                 User / Address / Site / Knowledge / Discuss / PageResult
    services/               各模块接口封装
    storage/                token 与服务器地址持久化
    app_state.dart          会话与当前用户状态（GetX）
  pages/                    每个页面独立目录，只有一个 *_page.dart 骨架文件
    <page>/
      <page>_page.dart      页面骨架（只负责组合控件与路由参数）
      <page>_controller.dart 页面状态与业务编排（调用 AppState / Service）
      widgets/              该页面的独立控件，每个控件一个文件
  widgets/                  跨页面复用的通用控件
  utils/                    校验规则与格式化函数
```

## 说明

- 主题使用 Material Design 3 默认组件样式，种子色为农场绿。
- 登录页表单卡片与主页底部导航使用 `liquid_glass_widgets` 的液态玻璃效果。
- 已开启 Android 明文 HTTP 访问（`usesCleartextTraffic`）与网络权限，便于连接本地后端。
- 图片若因后端静态目录缺失而加载失败，界面会显示占位图/文字头像，不影响功能使用。
