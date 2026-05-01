import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/alert_dialog.dart';
import 'package:meshica_mobile_app/presentation/components/app_alert_dialog.dart';
import 'package:meshica_mobile_app/presentation/components/app_success_snack_bar.dart';
import 'package:meshica_mobile_app/presentation/components/confirm_alert_dialog.dart';
import 'package:meshica_mobile_app/presentation/components/loading_overlay.dart';
import 'package:meshica_mobile_app/presentation/components/placeholder_page_scaffold.dart';
import 'package:meshica_mobile_app/presentation/extension/widget_ref_ex.dart';
import 'package:meshica_mobile_app/presentation/pages/profile/state/profile_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/profile/ui/components/profile_glass_circle_button.dart';
import 'package:meshica_mobile_app/presentation/pages/profile/ui/components/profile_name_section.dart';
import 'package:meshica_mobile_app/presentation/pages/profile/ui/components/profile_work_section.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/auth_session_controller.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/logout_action.dart';
import 'package:meshica_mobile_app/presentation/shared/error_message/resolve_error_message.dart';
import 'package:meshica_mobile_app/presentation/shared/login_account_info/current_user_id_provider.dart';
import 'package:meshica_mobile_app/presentation/shared/page_background.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key, this.userId});

  final String? userId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final isLogoutSubmitting = ref.watch(logoutActionProvider).isLoading;
    ref.handleAsyncValue<void>(
      context,
      logoutActionProvider,
      complete: (context, _) => _completeLogout(context),
      errorTitle: context.t.profile.logout.failureTitle,
    );
    final currentUserId = userId == null
        ? ref.watch(currentUserIdProvider)
        : null;
    final resolvedUserId = _resolveTargetUserId(currentUserId);
    if (userId == null && resolvedUserId == null) {
      return PlaceholderPageScaffold(
        title: context.t.profile.missingCurrentUser.title,
        description: context.t.profile.missingCurrentUser.description,
      );
    }

    final profileState = ref.watch(
      profilePageControllerProvider(userId: resolvedUserId!),
    );
    final backgroundImageUrl = profileState.asData?.value.avatarUrl?.trim();

    return Scaffold(
      body: LoadingOverlay(
        isLoading: isLogoutSubmitting,
        child: Stack(
          fit: StackFit.expand,
          children: [
            _ProfileBackground(imageUrl: backgroundImageUrl),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                child: profileState.when(
                  loading: () => Column(
                    children: [
                      _ProfileHeader(
                        canPop: Navigator.of(context).canPop(),
                        canEdit: false,
                        onBackPressed: () => Navigator.maybePop(context),
                      ),
                      Expanded(
                        child: Center(
                          child: CircularProgressIndicator(
                            valueColor: AlwaysStoppedAnimation(
                              colors.onBrandPrimary,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  error: (error, _) => Column(
                    children: [
                      _ProfileHeader(
                        canPop: Navigator.of(context).canPop(),
                        canEdit: false,
                        onBackPressed: () => Navigator.maybePop(context),
                      ),
                      Expanded(
                        child: Center(
                          child: AlertDialogSheet.error(
                            title: context.t.common.errorTitle,
                            message: resolveErrorMessage(error),
                            actionLabel: context.t.common.retry,
                            onActionPressed: () => _refreshProfile(
                              ref,
                              resolvedUserId: resolvedUserId,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  data: (profile) => Column(
                    children: [
                      _ProfileHeader(
                        canPop: Navigator.of(context).canPop(),
                        canEdit: profile.isLoginUser,
                        onBackPressed: () => Navigator.maybePop(context),
                        onEditPressed: () => _openEditPage(
                          context,
                          ref,
                          profile: profile,
                          resolvedUserId: resolvedUserId,
                        ),
                      ),
                      Expanded(
                        child: Column(
                          children: [
                            const Spacer(),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(32),
                                gradient: LinearGradient(
                                  begin: Alignment.topCenter,
                                  end: Alignment.bottomCenter,
                                  colors: [
                                    colors.heading.withValues(alpha: 0),
                                    colors.heading.withValues(alpha: 0.12),
                                  ],
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ProfileNameSection(profile: profile),
                                  const SizedBox(height: 28),
                                  ProfileWorkSection(
                                    organizationName: profile.organization.name,
                                  ),
                                ],
                              ),
                            ),
                            if (profile.isLoginUser) ...[
                              const SizedBox(height: 16),
                              _LogoutButton(
                                isLoading: isLogoutSubmitting,
                                onPressed: () => _confirmLogout(context, ref),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String? _resolveTargetUserId(String? currentUserId) {
    final targetUserId = (userId ?? currentUserId)?.trim();
    if (targetUserId == null || targetUserId.isEmpty) {
      return null;
    }

    return targetUserId;
  }

  void _refreshProfile(WidgetRef ref, {required String resolvedUserId}) {
    ref
        .read(profilePageControllerProvider(userId: resolvedUserId).notifier)
        .refresh();
  }

  void _completeLogout(BuildContext context) {
    final container = ProviderScope.containerOf(context, listen: false);
    const LoginRoute().go(context);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      container.read(authSessionControllerProvider.notifier).clear();
    });
  }

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final confirmed = await showAlertDialog<bool>(
      context: context,
      dialog: ConfirmAlertDialogSheet.error(
        title: context.t.profile.logout.confirmTitle,
        message: context.t.profile.logout.confirmMessage,
        cancelLabel: context.t.common.cancel,
        onCancelPressed: () => Navigator.of(
          context,
          rootNavigator: true,
        ).pop(false),
        confirmLabel: context.t.profile.logout.confirmAction,
        onConfirmPressed: () => Navigator.of(
          context,
          rootNavigator: true,
        ).pop(true),
      ),
    );
    if (!context.mounted || confirmed != true) {
      return;
    }

    await ref.read(logoutActionProvider.notifier).run();
  }

  Future<void> _openEditPage(
    BuildContext context,
    WidgetRef ref, {
    required Profile profile,
    required String resolvedUserId,
  }) async {
    final updatedProfile = await ProfileEditRoute($extra: profile)
        .push<Profile>(
          context,
        );
    if (!context.mounted || updatedProfile == null) {
      return;
    }

    ref
        .read(profilePageControllerProvider(userId: resolvedUserId).notifier)
        .applyUpdatedProfile(updatedProfile);
    showAppSuccessSnackBar(context, message: context.t.common.profileUpdated);
  }
}

class _LogoutButton extends StatelessWidget {
  const _LogoutButton({required this.isLoading, required this.onPressed});

  final bool isLoading;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final labelStyle = Theme.of(context).textTheme.labelLarge;

    return SizedBox(
      height: 56,
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.statusDangerForeground,
          backgroundColor: colors.statusDangerSurface.withValues(alpha: 0.92),
          side: BorderSide(
            color: colors.statusDangerForeground.withValues(alpha: 0.18),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
          textStyle: labelStyle,
        ),
        icon: const Icon(Icons.logout_rounded, size: 22),
        label: Text(context.t.profile.logout.button),
      ),
    );
  }
}

class _ProfileBackground extends StatelessWidget {
  const _ProfileBackground({this.imageUrl});

  final String? imageUrl;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final trimmedImageUrl = imageUrl?.trim();
    Widget solidBackground() => ColoredBox(color: colors.backgroundBottom);

    return Stack(
      fit: StackFit.expand,
      children: [
        if (trimmedImageUrl == null || trimmedImageUrl.isEmpty)
          solidBackground()
        else
          CachedNetworkImage(
            imageUrl: trimmedImageUrl,
            fit: BoxFit.cover,
            placeholder: (context, _) => solidBackground(),
            errorWidget: (context, _, _) => solidBackground(),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.08),
                Colors.black.withValues(alpha: 0.24),
                Colors.black.withValues(alpha: 0.78),
              ],
              stops: const [0, 0.45, 1],
            ),
          ),
        ),
        Positioned(
          top: 140,
          left: -60,
          child: AmbientGlow(
            size: 220,
            color: colors.heroGlow.withValues(alpha: 0.18),
          ),
        ),
        Positioned(
          right: -48,
          bottom: 180,
          child: AmbientGlow(
            size: 180,
            color: colors.brandPrimary.withValues(alpha: 0.14),
          ),
        ),
      ],
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.canPop,
    required this.canEdit,
    required this.onBackPressed,
    this.onEditPressed,
  }) : assert(!canEdit || onEditPressed != null);

  final bool canPop;
  final bool canEdit;
  final VoidCallback onBackPressed;
  final VoidCallback? onEditPressed;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        canPop
            ? ProfileGlassCircleButton(
                icon: Icons.arrow_back_rounded,
                onPressed: onBackPressed,
              )
            : const SizedBox(width: 48, height: 48),
        canEdit
            ? ProfileGlassCircleButton(
                icon: Icons.edit_outlined,
                onPressed: onEditPressed!,
              )
            : const SizedBox(width: 48, height: 48),
      ],
    );
  }
}
