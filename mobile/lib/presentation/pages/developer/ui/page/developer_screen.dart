import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:meshica_mobile_app/core/config/app_config.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/domain/model/developer_storage_snapshot.dart';
import 'package:meshica_mobile_app/domain/model/picked_local_image_file.dart';
import 'package:meshica_mobile_app/i18n/strings.g.dart';
import 'package:meshica_mobile_app/presentation/components/app_success_snack_bar.dart';
import 'package:meshica_mobile_app/presentation/components/error_state_view.dart';
import 'package:meshica_mobile_app/presentation/components/placeholder_page_scaffold.dart';
import 'package:meshica_mobile_app/presentation/pages/developer/state/developer_screen_controller.dart';
import 'package:meshica_mobile_app/presentation/pages/developer/state/developer_screen_page_state.dart';
import 'package:meshica_mobile_app/presentation/pages/developer/ui/components/developer_section_card.dart';
import 'package:meshica_mobile_app/presentation/pages/developer/ui/components/developer_value_tile.dart';
import 'package:meshica_mobile_app/presentation/shared/page_background.dart';

/// 非 production 環境でだけ使う開発者向け状態確認画面です。
class DeveloperScreen extends ConsumerWidget {
  const DeveloperScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!AppConfig.canShowDeveloperScreen) {
      return PlaceholderPageScaffold(
        title: context.t.developerScreen.unavailable.title,
        description: context.t.developerScreen.unavailable.description,
      );
    }

    final pageState = ref.watch(developerScreenControllerProvider);

    return pageState.when(
      loading: () => const _DeveloperLoadingView(),
      error: (error, _) => ErrorStateView(
        error: error,
        titleOverride: context.t.developerScreen.failure.title,
        contentOverride: context.t.developerScreen.failure.description,
        onPressed: () =>
            ref.read(developerScreenControllerProvider.notifier).refresh(),
      ),
      data: (state) => _DeveloperScreenContent(state: state, ref: ref),
    );
  }
}

/// 非 production 環境で開発者画面をモーダルボトムシートとして表示します。
Future<void> showDeveloperScreenModal(BuildContext context) {
  if (!AppConfig.canShowDeveloperScreen) {
    return Future<void>.value();
  }

  final colors = context.appColors;

  return showModalBottomSheet<void>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    backgroundColor: colors.transparent,
    barrierColor: colors.heading.withValues(alpha: 0.4),
    builder: (_) => const _DeveloperScreenModalSheet(),
  );
}

class _DeveloperScreenModalSheet extends StatelessWidget {
  const _DeveloperScreenModalSheet();

  @override
  Widget build(BuildContext context) {
    return const FractionallySizedBox(
      heightFactor: 0.94,
      alignment: Alignment.bottomCenter,
      child: ClipRRect(
        borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
        child: DeveloperScreen(),
      ),
    );
  }
}

class _DeveloperLoadingView extends StatelessWidget {
  const _DeveloperLoadingView();

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
      body: MeshicaGradientBackground(
        child: SafeArea(
          child: Center(
            child: CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation(colors.brandPrimary),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeveloperScreenContent extends StatelessWidget {
  const _DeveloperScreenContent({required this.state, required this.ref});

  final DeveloperScreenPageState state;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Scaffold(
      body: MeshicaGradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        IconButton.filledTonal(
                          tooltip: MaterialLocalizations.of(
                            context,
                          ).closeButtonTooltip,
                          onPressed: () => Navigator.of(
                            context,
                            rootNavigator: true,
                          ).maybePop(),
                          icon: const Icon(Icons.close_rounded),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                context.t.developerScreen.title,
                                style: theme.textTheme.headlineLarge?.copyWith(
                                  color: colors.heading,
                                  fontSize: 28,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                context.t.developerScreen.description,
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: colors.heading.withValues(alpha: 0.74),
                                  height: 1.45,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    _DartDefinesSection(state: state),
                    const SizedBox(height: 16),
                    _ProviderValuesSection(state: state),
                    const SizedBox(height: 16),
                    _ImagePickerTestSection(state: state, ref: ref),
                    const SizedBox(height: 16),
                    _LocalStorageSection(state: state, ref: ref),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DartDefinesSection extends StatelessWidget {
  const _DartDefinesSection({required this.state});

  final DeveloperScreenPageState state;

  @override
  Widget build(BuildContext context) {
    return DeveloperSectionCard(
      title: context.t.developerScreen.sections.dartDefines,
      description: context.t.developerScreen.sections.dartDefinesDescription,
      children: [
        DeveloperValueTile(
          label: 'APP_MODE',
          value: state.appMode,
          copyLabel: context.t.developerScreen.actions.copy,
          onCopy: () => _copyText(context, state.appMode),
        ),
        const SizedBox(height: 10),
        DeveloperValueTile(
          label: 'API_BASE_URL',
          value: _displayOptionalValue(
            state.apiBaseUrl,
            emptyLabel: context.t.developerScreen.values.unset,
          ),
          copyLabel: context.t.developerScreen.actions.copy,
          onCopy: _copyAction(context, state.apiBaseUrl),
        ),
        const SizedBox(height: 10),
        DeveloperValueTile(
          label: 'AUTH_REDIRECT_URI',
          value: _displayOptionalValue(
            state.authRedirectUri,
            emptyLabel: context.t.developerScreen.values.unset,
          ),
          copyLabel: context.t.developerScreen.actions.copy,
          onCopy: _copyAction(context, state.authRedirectUri),
        ),
      ],
    );
  }
}

class _ProviderValuesSection extends StatelessWidget {
  const _ProviderValuesSection({required this.state});

  final DeveloperScreenPageState state;

  @override
  Widget build(BuildContext context) {
    return DeveloperSectionCard(
      title: context.t.developerScreen.sections.providerValues,
      description: context.t.developerScreen.sections.providerValuesDescription,
      children: [
        DeveloperValueTile(
          label: context.t.developerScreen.fields.currentUserId,
          value: _displayOptionalValue(
            state.currentUserId,
            emptyLabel: context.t.developerScreen.values.unresolved,
          ),
          copyLabel: context.t.developerScreen.actions.copy,
          onCopy: _copyAction(context, state.currentUserId),
        ),
        const SizedBox(height: 10),
        DeveloperValueTile(
          label: context.t.developerScreen.fields.currentUserAvatarUrl,
          value: _displayOptionalValue(
            state.currentUserAvatarUrl,
            emptyLabel: context.t.developerScreen.values.unresolved,
          ),
          copyLabel: context.t.developerScreen.actions.copy,
          onCopy: _copyAction(context, state.currentUserAvatarUrl),
        ),
      ],
    );
  }
}

class _ImagePickerTestSection extends StatelessWidget {
  const _ImagePickerTestSection({required this.state, required this.ref});

  final DeveloperScreenPageState state;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final pickedImage = state.pickedTestImage;
    final editedImage = state.editedTestImage;
    final isImageActionRunning =
        state.isSaving || state.isPickingTestImage || state.isEditingTestImage;

    return DeveloperSectionCard(
      title: context.t.developerScreen.sections.imagePickerTest,
      description:
          context.t.developerScreen.sections.imagePickerTestDescription,
      children: [
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            ElevatedButton.icon(
              onPressed: isImageActionRunning
                  ? null
                  : () => _pickTestImage(
                      context,
                      ref,
                      LocalImagePickSource.gallery,
                    ),
              icon: state.isPickingTestImage
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    )
                  : const Icon(Icons.photo_library_rounded),
              label: Text(
                state.isPickingTestImage
                    ? context.t.developerScreen.imagePicker.picking
                    : context.t.developerScreen.imagePicker.pickFromGallery,
              ),
            ),
            ElevatedButton.icon(
              onPressed: isImageActionRunning
                  ? null
                  : () => _pickTestImage(
                      context,
                      ref,
                      LocalImagePickSource.camera,
                    ),
              icon: const Icon(Icons.photo_camera_rounded),
              label: Text(context.t.developerScreen.imagePicker.takePhoto),
            ),
            OutlinedButton.icon(
              onPressed: pickedImage == null || isImageActionRunning
                  ? null
                  : () => _editTestImage(context, ref),
              icon: state.isEditingTestImage
                  ? const SizedBox.square(
                      dimension: 18,
                      child: CircularProgressIndicator(strokeWidth: 2.4),
                    )
                  : const Icon(Icons.crop_rounded),
              label: Text(
                state.isEditingTestImage
                    ? context.t.developerScreen.imagePicker.editing
                    : context.t.developerScreen.imagePicker.editSelected,
              ),
            ),
          ],
        ),
        if (state.pickImageErrorMessage != null) ...[
          const SizedBox(height: 10),
          _InlineError(message: state.pickImageErrorMessage!),
        ],
        if (state.editImageErrorMessage != null) ...[
          const SizedBox(height: 10),
          _InlineError(message: state.editImageErrorMessage!),
        ],
        const SizedBox(height: 14),
        if (pickedImage == null)
          _EmptyNote(message: context.t.developerScreen.imagePicker.empty)
        else ...[
          _SubsectionTitle(
            title: context.t.developerScreen.imagePicker.pickedResultTitle,
          ),
          const SizedBox(height: 10),
          _PickedImageView(image: pickedImage),
          const SizedBox(height: 14),
          _SubsectionTitle(
            title: context.t.developerScreen.imagePicker.editedResultTitle,
          ),
          const SizedBox(height: 10),
          if (editedImage == null)
            _EmptyNote(
              message: context.t.developerScreen.imagePicker.editEmpty,
            )
          else
            _PickedImageView(image: editedImage),
        ],
      ],
    );
  }
}

class _PickedImageView extends StatelessWidget {
  const _PickedImageView({required this.image});

  final PickedLocalImageFile image;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DeveloperValueTile(
          label: context.t.developerScreen.fields.pickedImageFilename,
          value: image.filename,
          copyLabel: context.t.developerScreen.actions.copyValue,
          onCopy: () => _copyText(context, image.filename),
        ),
        const SizedBox(height: 10),
        DeveloperValueTile(
          label: context.t.developerScreen.fields.pickedImageContentType,
          value: _displayOptionalValue(
            image.contentType,
            emptyLabel: context.t.developerScreen.values.unset,
          ),
          copyLabel: context.t.developerScreen.actions.copyValue,
          onCopy: _copyAction(context, image.contentType),
        ),
        const SizedBox(height: 10),
        DeveloperValueTile(
          label: context.t.developerScreen.fields.pickedImageSizeBytes,
          value: _formatSizeBytes(image.sizeBytes),
          copyLabel: context.t.developerScreen.actions.copyValue,
          onCopy: () => _copyText(context, image.sizeBytes.toString()),
        ),
        const SizedBox(height: 10),
        DeveloperValueTile(
          label: context.t.developerScreen.fields.pickedImagePath,
          value: image.filePath,
          copyLabel: context.t.developerScreen.actions.copyValue,
          onCopy: () => _copyText(context, image.filePath),
        ),
      ],
    );
  }
}

class _LocalStorageSection extends StatelessWidget {
  const _LocalStorageSection({required this.state, required this.ref});

  final DeveloperScreenPageState state;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final snapshot = state.storageSnapshot;
    final colors = context.appColors;
    final theme = Theme.of(context);

    return DeveloperSectionCard(
      title: context.t.developerScreen.sections.localStorage,
      description: context.t.developerScreen.sections.localStorageDescription,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.surfaceMuted.withValues(alpha: 0.68),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(
              color: colors.surfaceBorder.withValues(alpha: 0.72),
            ),
          ),
          child: SwitchListTile.adaptive(
            title: Text(
              context.t.developerScreen.dummyToggle.title,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: colors.heading,
                fontWeight: FontWeight.w800,
              ),
            ),
            subtitle: Text(context.t.developerScreen.dummyToggle.description),
            value: snapshot.dummyToggleEnabled,
            onChanged:
                state.isSaving ||
                    state.isPickingTestImage ||
                    state.isEditingTestImage
                ? null
                : (value) => _saveDummyToggle(context, ref, value),
          ),
        ),
        if (state.saveErrorMessage != null) ...[
          const SizedBox(height: 10),
          _InlineError(message: state.saveErrorMessage!),
        ],
        const SizedBox(height: 18),
        _SubsectionTitle(title: context.t.developerScreen.sections.preferences),
        const SizedBox(height: 10),
        if (snapshot.preferences.isEmpty)
          _EmptyNote(message: context.t.developerScreen.empty.preferences)
        else
          for (var index = 0; index < snapshot.preferences.length; index++) ...[
            if (index > 0) const SizedBox(height: 10),
            _PreferenceEntryView(entry: snapshot.preferences[index]),
          ],
        const SizedBox(height: 18),
        _SubsectionTitle(
          title: context.t.developerScreen.sections.secureStorage,
        ),
        const SizedBox(height: 10),
        if (snapshot.secureStorageGroups.isEmpty)
          _EmptyNote(message: context.t.developerScreen.empty.secureStorage)
        else
          for (
            var index = 0;
            index < snapshot.secureStorageGroups.length;
            index++
          ) ...[
            if (index > 0) const SizedBox(height: 10),
            _SecureStorageStatusView(
              status: snapshot.secureStorageGroups[index],
            ),
          ],
        const SizedBox(height: 10),
        DeveloperValueTile(
          label: context.t.developerScreen.fields.sessionUserId,
          value: _displayOptionalValue(
            snapshot.sessionUserId,
            emptyLabel: context.t.developerScreen.values.unresolved,
          ),
          copyLabel: context.t.developerScreen.actions.copy,
          onCopy: _copyAction(context, snapshot.sessionUserId),
        ),
      ],
    );
  }
}

class _PreferenceEntryView extends StatelessWidget {
  const _PreferenceEntryView({required this.entry});

  final DeveloperPreferenceEntry entry;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DeveloperValueTile(
          label: context.t.developerScreen.fields.preferenceKey,
          value: entry.key,
          copyLabel: context.t.developerScreen.actions.copyKey,
          onCopy: () => _copyText(context, entry.key),
        ),
        const SizedBox(height: 8),
        DeveloperValueTile(
          label:
              '${context.t.developerScreen.fields.preferenceValue} (${_preferenceTypeLabel(context, entry.type)})',
          value: entry.value,
          copyLabel: context.t.developerScreen.actions.copyValue,
          onCopy: () => _copyText(context, entry.value),
        ),
      ],
    );
  }
}

class _SecureStorageStatusView extends StatelessWidget {
  const _SecureStorageStatusView({required this.status});

  final DeveloperSecureStorageGroupStatus status;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final statusColor = _secureStorageStatusColor(colors, status.status);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.surfaceMuted.withValues(alpha: 0.68),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.surfaceBorder.withValues(alpha: 0.72)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _secureStorageGroupLabel(context, status.group),
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.heading,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    context.t.developerScreen.secureStorage.detail(
                      present: status.presentKeyCount,
                      total: status.totalKeyCount,
                    ),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: colors.heading.withValues(alpha: 0.68),
                    ),
                  ),
                ],
              ),
            ),
            DecoratedBox(
              decoration: BoxDecoration(
                color: statusColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: statusColor.withValues(alpha: 0.28)),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                child: Text(
                  _secureStorageStatusLabel(context, status.status),
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: statusColor,
                    fontWeight: FontWeight.w800,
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

class _SubsectionTitle extends StatelessWidget {
  const _SubsectionTitle({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Text(
      title,
      style: Theme.of(context).textTheme.titleSmall?.copyWith(
        color: colors.heading,
        fontWeight: FontWeight.w800,
      ),
    );
  }
}

class _EmptyNote extends StatelessWidget {
  const _EmptyNote({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Text(
      message,
      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
        color: colors.heading.withValues(alpha: 0.68),
        height: 1.45,
      ),
    );
  }
}

class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.statusDangerSurface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Text(
          message,
          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
            color: colors.statusDangerForeground,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

String _displayOptionalValue(
  String? value, {
  required String emptyLabel,
}) {
  if (value == null || value.isEmpty) {
    return emptyLabel;
  }

  return value;
}

VoidCallback? _copyAction(BuildContext context, String? value) {
  if (value == null || value.isEmpty) {
    return null;
  }

  return () => _copyText(context, value);
}

Future<void> _copyText(BuildContext context, String value) async {
  await Clipboard.setData(ClipboardData(text: value));
  if (!context.mounted) {
    return;
  }

  showAppSuccessSnackBar(
    context,
    message: context.t.developerScreen.snackBar.copied,
  );
}

Future<void> _saveDummyToggle(
  BuildContext context,
  WidgetRef ref,
  bool value,
) async {
  final isSaved = await ref
      .read(developerScreenControllerProvider.notifier)
      .setDummyToggleEnabled(isEnabled: value);
  if (!context.mounted || !isSaved) {
    return;
  }

  showAppSuccessSnackBar(
    context,
    message: context.t.developerScreen.snackBar.saved,
  );
}

Future<void> _pickTestImage(
  BuildContext context,
  WidgetRef ref,
  LocalImagePickSource source,
) async {
  final isPicked = await ref
      .read(developerScreenControllerProvider.notifier)
      .pickTestImage(source: source);
  if (!context.mounted || !isPicked) {
    return;
  }

  showAppSuccessSnackBar(
    context,
    message: context.t.developerScreen.snackBar.imagePicked,
  );
}

Future<void> _editTestImage(BuildContext context, WidgetRef ref) async {
  final isEdited = await ref
      .read(developerScreenControllerProvider.notifier)
      .editTestImage();
  if (!context.mounted || !isEdited) {
    return;
  }

  showAppSuccessSnackBar(
    context,
    message: context.t.developerScreen.snackBar.imageEdited,
  );
}

String _formatSizeBytes(int sizeBytes) {
  if (sizeBytes >= 1024 * 1024) {
    return '${(sizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  if (sizeBytes >= 1024) {
    return '${(sizeBytes / 1024).toStringAsFixed(1)} KB';
  }

  return '$sizeBytes B';
}

String _preferenceTypeLabel(
  BuildContext context,
  DeveloperPreferenceValueType type,
) {
  return switch (type) {
    DeveloperPreferenceValueType.boolValue =>
      context.t.developerScreen.preferenceTypes.boolValue,
    DeveloperPreferenceValueType.intValue =>
      context.t.developerScreen.preferenceTypes.intValue,
    DeveloperPreferenceValueType.doubleValue =>
      context.t.developerScreen.preferenceTypes.doubleValue,
    DeveloperPreferenceValueType.stringValue =>
      context.t.developerScreen.preferenceTypes.stringValue,
    DeveloperPreferenceValueType.stringListValue =>
      context.t.developerScreen.preferenceTypes.stringListValue,
    DeveloperPreferenceValueType.unsupported =>
      context.t.developerScreen.preferenceTypes.unsupported,
  };
}

String _secureStorageGroupLabel(
  BuildContext context,
  DeveloperSecureStorageGroup group,
) {
  return switch (group) {
    DeveloperSecureStorageGroup.sessionCredential =>
      context.t.developerScreen.secureStorage.groups.sessionCredential,
    DeveloperSecureStorageGroup.pendingAuthFlow =>
      context.t.developerScreen.secureStorage.groups.pendingAuthFlow,
    DeveloperSecureStorageGroup.installGuard =>
      context.t.developerScreen.secureStorage.groups.installGuard,
  };
}

String _secureStorageStatusLabel(
  BuildContext context,
  DeveloperSecureStoragePresenceStatus status,
) {
  return switch (status) {
    DeveloperSecureStoragePresenceStatus.exists =>
      context.t.developerScreen.secureStorage.status.exists,
    DeveloperSecureStoragePresenceStatus.empty =>
      context.t.developerScreen.secureStorage.status.empty,
    DeveloperSecureStoragePresenceStatus.unknown =>
      context.t.developerScreen.secureStorage.status.unknown,
  };
}

Color _secureStorageStatusColor(
  AppColorTokens colors,
  DeveloperSecureStoragePresenceStatus status,
) {
  return switch (status) {
    DeveloperSecureStoragePresenceStatus.exists => colors.brandPrimary,
    DeveloperSecureStoragePresenceStatus.empty => colors.fieldIcon,
    DeveloperSecureStoragePresenceStatus.unknown =>
      colors.statusDangerForeground,
  };
}
