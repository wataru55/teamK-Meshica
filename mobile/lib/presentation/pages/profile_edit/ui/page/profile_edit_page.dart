import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/routing/app_router.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/domain/model/picked_local_image_file.dart';
import 'package:meshica_mobile_app/domain/model/profile.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/alert_dialog.dart';
import 'package:meshica_mobile_app/presentation/components/app_alert_dialog.dart';
import 'package:meshica_mobile_app/presentation/components/app_success_snack_bar.dart';
import 'package:meshica_mobile_app/presentation/components/confirm_alert_dialog.dart';
import 'package:meshica_mobile_app/presentation/components/loading_overlay.dart';
import 'package:meshica_mobile_app/presentation/components/profile_image_icon.dart';
import 'package:meshica_mobile_app/presentation/extension/widget_ref_ex.dart';
import 'package:meshica_mobile_app/presentation/pages/profile_edit/state/profile_edit_page_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/profile_edit/state/profile_edit_page_state.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/auth_session_controller.dart';
import 'package:meshica_mobile_app/presentation/shared/auth/logout_action.dart';
import 'package:meshica_mobile_app/presentation/shared/error_message/resolve_error_message.dart';
import 'package:meshica_mobile_app/presentation/shared/page_background.dart';

const _profileNameMaxLength = 50;
const _profileBioMaxLength = 500;

class ProfileEditPage extends HookConsumerWidget {
  const ProfileEditPage({super.key, required this.initialProfile});

  final Profile initialProfile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final controllerProvider = profileEditPageControllerProvider(
      initialProfile: initialProfile,
    );
    final pageState = ref.watch(controllerProvider);
    final nameController = useTextEditingController();
    final bioController = useTextEditingController();
    final initializedUserId = useRef<String?>(null);
    final loadedState = pageState.asData?.value;
    final isLogoutSubmitting = ref.watch(logoutActionProvider).isLoading;

    ref.handleAsyncValue<void>(
      context,
      logoutActionProvider,
      complete: (context, _) => _completeLogout(context),
      errorTitle: context.t.profile.logout.failureTitle,
    );

    useListenable(nameController);
    useListenable(bioController);

    useEffect(() {
      if (loadedState == null) {
        return null;
      }
      if (initializedUserId.value == loadedState.profile.userId) {
        return null;
      }

      nameController.text = loadedState.profile.name;
      bioController.text = loadedState.profile.bio ?? '';
      initializedUserId.value = loadedState.profile.userId;
      return null;
    }, [loadedState?.profile.userId]);

    return pageState.when(
      loading: () => Scaffold(
        backgroundColor: colors.backgroundBase,
        body: MeshicaGradientBackground(
          bottomColor: colors.backgroundBottom.withValues(alpha: 0.82),
          child: Stack(
            children: [
              Positioned(
                top: -56,
                right: -48,
                child: AmbientGlow(
                  size: 220,
                  color: colors.heroGlow.withValues(alpha: 0.12),
                ),
              ),
              Positioned(
                top: 360,
                left: -72,
                child: AmbientGlow(
                  size: 240,
                  color: colors.brandPrimary.withValues(alpha: 0.06),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    _Header(
                      isSubmitting: false,
                      canSave: false,
                      onBackPressed: () => Navigator.maybePop(context),
                      onSavePressed: () {},
                    ),
                    const Expanded(child: _EditProfileLoading()),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      error: (error, _) => Scaffold(
        backgroundColor: colors.backgroundBase,
        body: MeshicaGradientBackground(
          bottomColor: colors.backgroundBottom.withValues(alpha: 0.82),
          child: Stack(
            children: [
              Positioned(
                top: -56,
                right: -48,
                child: AmbientGlow(
                  size: 220,
                  color: colors.heroGlow.withValues(alpha: 0.12),
                ),
              ),
              Positioned(
                top: 360,
                left: -72,
                child: AmbientGlow(
                  size: 240,
                  color: colors.brandPrimary.withValues(alpha: 0.06),
                ),
              ),
              SafeArea(
                child: Column(
                  children: [
                    _Header(
                      isSubmitting: false,
                      canSave: false,
                      onBackPressed: () => Navigator.maybePop(context),
                      onSavePressed: () {},
                    ),
                    Expanded(
                      child: Center(
                        child: AlertDialogSheet.error(
                          title: context.t.common.errorTitle,
                          message: resolveErrorMessage(error),
                          actionLabel: context.t.common.retry,
                          onActionPressed: () {
                            ref.read(controllerProvider.notifier).refresh();
                          },
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
      data: (data) => PopScope<Profile?>(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop ||
              data.isSubmitting ||
              data.isAvatarUploadInProgress ||
              isLogoutSubmitting) {
            return;
          }

          _closeEditPage(context, latestProfile: data.profile);
        },
        child: Scaffold(
          backgroundColor: colors.backgroundBase,
          body: LoadingOverlay(
            isLoading: isLogoutSubmitting,
            child: MeshicaGradientBackground(
              bottomColor: colors.backgroundBottom.withValues(alpha: 0.82),
              child: Stack(
                children: [
                  Positioned(
                    top: -56,
                    right: -48,
                    child: AmbientGlow(
                      size: 220,
                      color: colors.heroGlow.withValues(alpha: 0.12),
                    ),
                  ),
                  Positioned(
                    top: 360,
                    left: -72,
                    child: AmbientGlow(
                      size: 240,
                      color: colors.brandPrimary.withValues(alpha: 0.06),
                    ),
                  ),
                  SafeArea(
                    child: Column(
                      children: [
                        _Header(
                          isSubmitting:
                              data.isSubmitting ||
                              data.isAvatarUploadInProgress ||
                              isLogoutSubmitting,
                          canSave: _canSave(
                            loadedState: data,
                            name: nameController.text,
                            bio: bioController.text,
                          ),
                          onBackPressed: () => _closeEditPage(
                            context,
                            latestProfile: data.profile,
                          ),
                          onSavePressed: () => _saveProfile(
                            context,
                            ref,
                            name: nameController.text,
                            bio: bioController.text,
                          ),
                        ),
                        Expanded(
                          child: _EditProfileBody(
                            state: data,
                            nameController: nameController,
                            bioController: bioController,
                            isLogoutSubmitting: isLogoutSubmitting,
                            onChanged: () {
                              ref
                                  .read(controllerProvider.notifier)
                                  .clearSubmissionError();
                            },
                            onSubmissionErrorDismissed: () {
                              ref
                                  .read(controllerProvider.notifier)
                                  .clearSubmissionError();
                            },
                            onAvatarChangePressed: () => _changeAvatar(
                              context,
                              ref,
                            ),
                            onLogoutPressed: () => _confirmLogout(context, ref),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  bool _canSave({
    required ProfileEditPageState? loadedState,
    required String name,
    required String bio,
  }) {
    if (loadedState == null ||
        loadedState.isSubmitting ||
        loadedState.isAvatarUploadInProgress) {
      return false;
    }
    if (name.trim().isEmpty) {
      return false;
    }
    if (name.runes.length > _profileNameMaxLength ||
        bio.runes.length > _profileBioMaxLength) {
      return false;
    }

    return name != loadedState.profile.name ||
        bio != (loadedState.profile.bio ?? '');
  }

  Future<void> _saveProfile(
    BuildContext context,
    WidgetRef ref, {
    required String name,
    required String bio,
  }) async {
    final updatedProfile = await ref
        .read(
          profileEditPageControllerProvider(
            initialProfile: initialProfile,
          ).notifier,
        )
        .save(name: name, bio: bio);
    if (!context.mounted || updatedProfile == null) {
      return;
    }

    Navigator.of(context).pop<Profile>(updatedProfile);
  }

  void _closeEditPage(
    BuildContext context, {
    required Profile latestProfile,
  }) {
    Navigator.of(
      context,
    ).pop<Profile>(latestProfile == initialProfile ? null : latestProfile);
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

  Future<void> _changeAvatar(BuildContext context, WidgetRef ref) async {
    final source = await showModalBottomSheet<LocalImagePickSource>(
      context: context,
      showDragHandle: true,
      builder: (context) => const _AvatarSourceSheet(),
    );
    if (!context.mounted || source == null) {
      return;
    }

    final controllerProvider = profileEditPageControllerProvider(
      initialProfile: initialProfile,
    );
    final updatedProfile = await ref
        .read(controllerProvider.notifier)
        .uploadAvatar(source: source);
    if (!context.mounted) {
      return;
    }

    final latestState = ref.read(controllerProvider).asData?.value;
    if (updatedProfile != null) {
      showAppSuccessSnackBar(
        context,
        message: context.t.profileEdit.avatarUploadSuccess,
      );
      return;
    }
    if (latestState?.avatarUploadStatus == ProfileAvatarUploadStatus.failure) {
      _showAvatarFailureSnackBar(
        context,
        latestState?.avatarUploadErrorMessage ??
            context.t.profileEdit.avatarUploadFailure,
      );
    }
  }

  void _showAvatarFailureSnackBar(BuildContext context, String message) {
    final colors = context.appColors;
    final messenger = ScaffoldMessenger.of(context);

    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            message,
            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: colors.heading,
              height: 1.35,
            ),
          ),
          behavior: SnackBarBehavior.floating,
          elevation: 0,
          backgroundColor: colors.statusDangerSurface,
          margin: const EdgeInsets.fromLTRB(24, 0, 24, 24),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
            side: BorderSide(
              color: colors.statusDangerForeground.withValues(alpha: 0.18),
            ),
          ),
        ),
      );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.isSubmitting,
    required this.canSave,
    required this.onBackPressed,
    required this.onSavePressed,
  });

  final bool isSubmitting;
  final bool canSave;
  final VoidCallback onBackPressed;
  final VoidCallback onSavePressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 16),
      child: SizedBox(
        height: 48,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 80),
              child: Text(
                context.t.profileEdit.title,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.heading,
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerLeft,
              child: IconButton(
                onPressed: isSubmitting ? null : onBackPressed,
                icon: Icon(
                  Icons.arrow_back_rounded,
                  color: colors.brandPrimary,
                  size: 22,
                ),
              ),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: isSubmitting
                  ? Padding(
                      padding: const EdgeInsets.only(right: 14),
                      child: SizedBox.square(
                        dimension: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.4,
                          valueColor: AlwaysStoppedAnimation(
                            colors.brandPrimary,
                          ),
                        ),
                      ),
                    )
                  : TextButton(
                      onPressed: canSave ? onSavePressed : null,
                      style: TextButton.styleFrom(
                        foregroundColor: colors.brandPrimary,
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        textStyle: theme.textTheme.bodyLarge?.copyWith(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      child: Text(context.t.common.save),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EditProfileLoading extends StatelessWidget {
  const _EditProfileLoading();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Center(
      child: CircularProgressIndicator(
        valueColor: AlwaysStoppedAnimation(colors.brandPrimary),
      ),
    );
  }
}

class _EditProfileBody extends StatelessWidget {
  const _EditProfileBody({
    required this.state,
    required this.nameController,
    required this.bioController,
    required this.isLogoutSubmitting,
    required this.onChanged,
    required this.onSubmissionErrorDismissed,
    required this.onAvatarChangePressed,
    required this.onLogoutPressed,
  });

  final ProfileEditPageState state;
  final TextEditingController nameController;
  final TextEditingController bioController;
  final bool isLogoutSubmitting;
  final VoidCallback onChanged;
  final VoidCallback onSubmissionErrorDismissed;
  final VoidCallback onAvatarChangePressed;
  final VoidCallback onLogoutPressed;

  @override
  Widget build(BuildContext context) {
    final profile = state.profile;
    final isNameValid = nameController.text.trim().isNotEmpty;
    final submissionErrorMessage = state.submissionErrorMessage;

    return LayoutBuilder(
      builder: (context, constraints) {
        final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

        return SingleChildScrollView(
          padding: EdgeInsets.only(bottom: bottomInset + 40),
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight,
                maxWidth: 720,
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 12),
                    _ProfileAvatarSection(
                      state: state,
                      onAvatarChangePressed: onAvatarChangePressed,
                    ),
                    const SizedBox(height: 40),
                    _FormSection(
                      title: context.t.profileEdit.sections.profile,
                      children: [
                        _EditableField(
                          label: context.t.profileEdit.fields.name,
                          controller: nameController,
                          onChanged: (_) => onChanged(),
                          maxLength: _profileNameMaxLength,
                          errorText: isNameValid
                              ? null
                              : context.t.profileEdit.nameRequired,
                        ),
                        _EditableField(
                          label: context.t.profileEdit.fields.bio,
                          controller: bioController,
                          onChanged: (_) => onChanged(),
                          isMultiline: true,
                          minLines: 4,
                          maxLines: 6,
                          maxLength: _profileBioMaxLength,
                          hintText: context.t.profileEdit.bioPlaceholder,
                        ),
                      ],
                    ),
                    const SizedBox(height: 32),
                    _FormSection(
                      title: context.t.profileEdit.sections.workInfo,
                      children: [
                        _ReadonlyField(
                          label: context.t.profileEdit.fields.organization,
                          value: profile.organization.name,
                          icon: Icons.apartment_outlined,
                        ),
                      ],
                    ),
                    if (submissionErrorMessage != null) ...[
                      const SizedBox(height: 20),
                      AlertDialogSheet.error(
                        title: context.t.common.errorTitle,
                        message: submissionErrorMessage,
                        actionLabel: context.t.common.confirm,
                        onActionPressed: onSubmissionErrorDismissed,
                      ),
                    ],
                    if (profile.isLoginUser) ...[
                      const SizedBox(height: 32),
                      _LogoutButton(
                        isLoading: isLogoutSubmitting,
                        onPressed: onLogoutPressed,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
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

class _ProfileAvatarSection extends StatelessWidget {
  const _ProfileAvatarSection({
    required this.state,
    required this.onAvatarChangePressed,
  });

  final ProfileEditPageState state;
  final VoidCallback onAvatarChangePressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = context.appColors;
    final statusMessage = _statusMessage(context, state);
    final isBusy = state.isSubmitting || state.isAvatarUploadInProgress;

    return Column(
      children: [
        _ProfileAvatarWithProgress(state: state),
        const SizedBox(height: 16),
        OutlinedButton.icon(
          onPressed: isBusy ? null : onAvatarChangePressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: colors.brandPrimary,
            side: BorderSide(
              color: colors.brandPrimary.withValues(alpha: 0.28),
            ),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(999),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            textStyle: theme.textTheme.bodyLarge?.copyWith(
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
          icon: Icon(
            state.avatarUploadStatus == ProfileAvatarUploadStatus.failure
                ? Icons.refresh_rounded
                : Icons.add_a_photo_outlined,
            size: 18,
          ),
          label: Text(
            state.avatarUploadStatus == ProfileAvatarUploadStatus.failure
                ? context.t.profileEdit.avatarRetry
                : context.t.profileEdit.avatarAction,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          statusMessage ?? '',
          style: theme.textTheme.bodySmall?.copyWith(
            color: state.avatarUploadStatus == ProfileAvatarUploadStatus.failure
                ? colors.statusDangerForeground
                : colors.fieldHint,
            fontWeight: FontWeight.w600,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  String? _statusMessage(BuildContext context, ProfileEditPageState state) {
    return switch (state.avatarUploadStatus) {
      ProfileAvatarUploadStatus.picking =>
        context.t.profileEdit.avatarStatus.picking,
      ProfileAvatarUploadStatus.cropping =>
        context.t.profileEdit.avatarStatus.cropping,
      ProfileAvatarUploadStatus.processing =>
        context.t.profileEdit.avatarStatus.processing,
      ProfileAvatarUploadStatus.preparing =>
        context.t.profileEdit.avatarStatus.preparing,
      ProfileAvatarUploadStatus.uploading =>
        context.t.profileEdit.avatarStatus.uploading,
      ProfileAvatarUploadStatus.finalizing =>
        context.t.profileEdit.avatarStatus.finalizing,
      ProfileAvatarUploadStatus.failure =>
        state.avatarUploadErrorMessage ??
            context.t.profileEdit.avatarUploadFailure,
      ProfileAvatarUploadStatus.editing ||
      ProfileAvatarUploadStatus.success ||
      ProfileAvatarUploadStatus.canceled => null,
    };
  }
}

class _ProfileAvatarWithProgress extends StatelessWidget {
  const _ProfileAvatarWithProgress({required this.state});

  final ProfileEditPageState state;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final progress = state.avatarUploadProgress;

    return Stack(
      alignment: Alignment.center,
      children: [
        _ProfileAvatar(avatarUrl: state.profile.avatarUrl),
        if (state.isAvatarUploadInProgress)
          Container(
            width: 144,
            height: 144,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.heading.withValues(alpha: 0.34),
            ),
            child: Center(
              child: SizedBox.square(
                dimension: 52,
                child: CircularProgressIndicator(
                  value: progress?.ratio,
                  strokeWidth: 4,
                  valueColor: AlwaysStoppedAnimation(colors.onBrandPrimary),
                  backgroundColor: colors.onBrandPrimary.withValues(alpha: 0.2),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _ProfileAvatar extends StatelessWidget {
  const _ProfileAvatar({required this.avatarUrl});

  final String? avatarUrl;

  @override
  Widget build(BuildContext context) {
    final trimmedAvatarUrl = avatarUrl?.trim();
    if (trimmedAvatarUrl == null || trimmedAvatarUrl.isEmpty) {
      return const _ProfileAvatarPlaceholder(size: 144);
    }

    return ProfileImageIcon(size: 144, imageUrl: trimmedAvatarUrl);
  }
}

class _AvatarSourceSheet extends StatelessWidget {
  const _AvatarSourceSheet();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 8, 24, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              context.t.profileEdit.avatarSourceTitle,
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.heading,
                fontSize: 18,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            _AvatarSourceTile(
              icon: Icons.photo_library_outlined,
              label: context.t.profileEdit.avatarSourceGallery,
              onTap: () =>
                  Navigator.of(context).pop(LocalImagePickSource.gallery),
            ),
            const SizedBox(height: 8),
            _AvatarSourceTile(
              icon: Icons.photo_camera_outlined,
              label: context.t.profileEdit.avatarSourceCamera,
              onTap: () =>
                  Navigator.of(context).pop(LocalImagePickSource.camera),
            ),
          ],
        ),
      ),
    );
  }
}

class _AvatarSourceTile extends StatelessWidget {
  const _AvatarSourceTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Material(
      color: colors.surfaceMuted,
      borderRadius: BorderRadius.circular(24),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(24),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
          child: Row(
            children: [
              Icon(icon, color: colors.brandPrimary, size: 22),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.heading,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileAvatarPlaceholder extends StatelessWidget {
  const _ProfileAvatarPlaceholder({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: colors.surfaceMuted,
        border: Border.all(color: colors.surfaceBorder),
      ),
      child: Icon(
        Icons.person_rounded,
        size: size * 0.42,
        color: colors.fieldIcon,
      ),
    );
  }
}

class _FormSection extends StatelessWidget {
  const _FormSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              title,
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.brandPrimary,
                fontSize: 24,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Container(
                height: 4,
                decoration: BoxDecoration(
                  color: colors.surfaceBorder.withValues(alpha: 0.56),
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        ...children,
      ],
    );
  }
}

class _EditableField extends StatelessWidget {
  const _EditableField({
    required this.label,
    required this.controller,
    required this.onChanged,
    this.errorText,
    this.hintText,
    this.isMultiline = false,
    this.minLines,
    this.maxLines,
    this.maxLength,
  });

  final String label;
  final TextEditingController controller;
  final ValueChanged<String> onChanged;
  final String? errorText;
  final String? hintText;
  final bool isMultiline;
  final int? minLines;
  final int? maxLines;
  final int? maxLength;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(isMultiline ? 24 : 999),
      borderSide: BorderSide.none,
    );
    final focusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(isMultiline ? 24 : 999),
      borderSide: BorderSide(color: colors.brandPrimary),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Text(
                  label,
                  style: theme.textTheme.bodyLarge?.copyWith(
                    color: colors.brandPrimary,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 1.2,
                  ),
                ),
                if (maxLength != null) ...[
                  const Spacer(),
                  Text(
                    context.t.profileEdit.characterCounter(
                      current: controller.text.runes.length,
                      max: maxLength!,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.fieldHint,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: controller,
            onChanged: onChanged,
            inputFormatters: maxLength == null
                ? null
                : [_RuneLengthLimitingTextInputFormatter(maxLength!)],
            minLines: minLines,
            maxLines: maxLines ?? (isMultiline ? 6 : 1),
            keyboardType: isMultiline
                ? TextInputType.multiline
                : TextInputType.text,
            style: theme.textTheme.bodyLarge,
            decoration: InputDecoration(
              hintText: hintText,
              errorText: errorText,
              filled: true,
              fillColor: colors.surfaceMuted,
              border: border,
              enabledBorder: border,
              focusedBorder: focusedBorder,
              errorBorder: focusedBorder.copyWith(
                borderSide: BorderSide(color: colors.statusDangerForeground),
              ),
              focusedErrorBorder: focusedBorder.copyWith(
                borderSide: BorderSide(color: colors.statusDangerForeground),
              ),
              contentPadding: EdgeInsets.symmetric(
                horizontal: 24,
                vertical: isMultiline ? 20 : 20,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _RuneLengthLimitingTextInputFormatter extends TextInputFormatter {
  const _RuneLengthLimitingTextInputFormatter(this.maxLength);

  final int maxLength;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (newValue.text.runes.length <= maxLength) {
      return newValue;
    }

    final truncated = String.fromCharCodes(
      newValue.text.runes.take(maxLength),
    );
    return TextEditingValue(
      text: truncated,
      selection: TextSelection.collapsed(offset: truncated.length),
    );
  }
}

class _ReadonlyField extends StatelessWidget {
  const _ReadonlyField({
    required this.label,
    required this.value,
    required this.icon,
  });

  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              label,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.brandPrimary,
                fontSize: 12,
                fontWeight: FontWeight.w800,
                letterSpacing: 1.2,
              ),
            ),
          ),
          const SizedBox(height: 8),
          DecoratedBox(
            decoration: BoxDecoration(
              color: colors.surfaceMuted.withValues(alpha: 0.82),
              borderRadius: BorderRadius.circular(999),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Row(
                children: [
                  Icon(icon, size: 22, color: colors.fieldIcon),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      value,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: colors.heading,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
