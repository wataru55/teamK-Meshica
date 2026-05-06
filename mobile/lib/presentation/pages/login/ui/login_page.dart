import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/presentation/pages/login/state/login_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/login/state/login_page_state.dart';
import 'package:meshica_mobile_app/presentation/pages/login/ui/components/login_form.dart';
import 'package:meshica_mobile_app/presentation/pages/login/ui/components/login_hero_section.dart';
import 'package:meshica_mobile_app/presentation/pages/login/ui/components/login_page_layout_metrics.dart';

/// ログイン導線の初期画面を構成し、入力欄と CTA を表示するページです。
class LoginPage extends HookConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final pageState = ref.watch(loginPageControllerProvider);
    final emailController = useTextEditingController();
    useListenable(emailController);
    final canSubmit =
        emailController.text.trim().isNotEmpty && !pageState.isBusy;

    ref.listen(loginPageControllerProvider, (previous, next) {
      if (previous?.phase == LoginPagePhase.success ||
          next.phase != LoginPagePhase.success) {
        return;
      }
      if (!context.mounted) {
        return;
      }

      const HomeTabRoute().go(context);
    });

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light.copyWith(
        statusBarColor: Colors.transparent,
        systemNavigationBarColor: colors.loginBackground,
        systemNavigationBarIconBrightness: Brightness.dark,
      ),
      child: Scaffold(
        backgroundColor: colors.loginBackground,
        body: LayoutBuilder(
          builder: (context, constraints) {
            final metrics = LoginPageLayoutMetrics.fromConstraints(
              constraints,
            );

            return SingleChildScrollView(
              physics: const ClampingScrollPhysics(),
              child: ConstrainedBox(
                constraints: BoxConstraints(minHeight: constraints.maxHeight),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    LoginHeroSection(height: metrics.heroHeight),
                    LoginForm(
                      pageState: pageState,
                      emailController: emailController,
                      canSubmit: canSubmit,
                      horizontalPadding: metrics.horizontalPadding,
                      topPadding: metrics.formTopPadding,
                      descriptionToFieldSpacing:
                          metrics.descriptionToFieldSpacing,
                      fieldToButtonSpacing: metrics.fieldToButtonSpacing,
                      fieldHeight: metrics.fieldHeight,
                      buttonHeight: metrics.buttonHeight,
                      onEmailChanged: ref
                          .read(loginPageControllerProvider.notifier)
                          .updateEmail,
                      onEmailSubmitted: (_) =>
                          _submitLogin(ref, emailController.text),
                      onSubmitPressed: () =>
                          _submitLogin(ref, emailController.text),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

Future<void> _submitLogin(WidgetRef ref, String email) async {
  final controller = ref.read(loginPageControllerProvider.notifier);
  controller.updateEmail(email);
  await controller.submit();
}
