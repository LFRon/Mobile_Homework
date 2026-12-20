import 'package:material_ui/material_ui.dart';

import '../backend/models/address.dart';
import '../backend/models/site.dart';
import '../pages/address_form/address_form_page.dart';
import '../pages/address_list/address_list_page.dart';
import '../pages/knowledge_detail/knowledge_detail_page.dart';
import '../pages/profile_edit/profile_edit_page.dart';
import '../pages/register/register_page.dart';
import '../pages/site_form/site_form_page.dart';
import 'app_routes.dart';
import 'auth_gate.dart';

/// 集中式路由表：页面之间只通过路由名称和参数通信。
class AppRouter {
  const AppRouter._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.register:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const RegisterPage(),
        );
      case AppRoutes.siteForm:
        return MaterialPageRoute<bool>(
          settings: settings,
          builder: (_) => SiteFormPage(initial: settings.arguments as Site?),
        );
      case AppRoutes.knowledgeDetail:
        final knowledgeId = settings.arguments;
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => KnowledgeDetailPage(
            knowledgeId: knowledgeId is int ? knowledgeId : int.tryParse('$knowledgeId') ?? 0,
          ),
        );
      case AppRoutes.profileEdit:
        return MaterialPageRoute<bool>(
          settings: settings,
          builder: (_) => const ProfileEditPage(),
        );
      case AppRoutes.addressList:
        final args = settings.arguments is AddressListArgs
            ? settings.arguments as AddressListArgs
            : const AddressListArgs();
        return MaterialPageRoute<Object?>(
          settings: settings,
          builder: (_) => AddressListPage(selectMode: args.selectMode),
        );
      case AppRoutes.addressForm:
        return MaterialPageRoute<bool>(
          settings: settings,
          builder: (_) => AddressFormPage(initial: settings.arguments as Address?),
        );
      default:
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => const AuthGate(),
        );
    }
  }
}
