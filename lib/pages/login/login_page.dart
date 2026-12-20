import 'package:get/get.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/app_routes.dart';
import 'login_controller.dart';
import 'widgets/login_form.dart';
import 'widgets/login_glow_blob.dart';
import 'widgets/login_header.dart';

/// 登录页：渐变背景 + 液态玻璃表单卡片。
class LoginPage extends GetView<LoginController> {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              colorScheme.primaryContainer,
              colorScheme.surface,
              const Color(0xFFF1F8E9),
            ],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -60,
              right: -40,
              child: LoginGlowBlob(
                color: colorScheme.primary.withValues(alpha: 0.28),
                size: 220,
              ),
            ),
            Positioned(
              top: 180,
              left: -70,
              child: LoginGlowBlob(
                color: colorScheme.tertiary.withValues(alpha: 0.20),
                size: 200,
              ),
            ),
            Positioned(
              bottom: -50,
              right: 40,
              child: LoginGlowBlob(
                color: colorScheme.secondary.withValues(alpha: 0.22),
                size: 240,
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: Column(
                      children: [
                        const LoginHeader(),
                        const SizedBox(height: 24),
                        GlassContainer(
                          useOwnLayer: true,
                          padding: const EdgeInsets.all(20),
                          shape: const LiquidRoundedSuperellipse(
                            borderRadius: 28,
                          ),
                          settings: const LiquidGlassSettings(
                            thickness: 24,
                            blur: 14,
                            chromaticAberration: 0.015,
                          ),
                          child: LoginForm(
                            controller: controller,
                            onRegister: () => Navigator.of(
                              context,
                            ).pushNamed(AppRoutes.register),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
