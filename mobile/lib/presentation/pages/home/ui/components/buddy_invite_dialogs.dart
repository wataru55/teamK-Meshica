part of '../home_page.dart';

Future<void> _showBuddyInviteCodeDialog({
  required BuildContext context,
  required WidgetRef ref,
}) async {
  final canFetchCurrentLocation = await ref
      .read(createMyInviteCodeActionProvider.notifier)
      .canFetchCurrentLocation();
  if (!context.mounted) {
    return;
  }

  if (!canFetchCurrentLocation) {
    _showBuddyLocationRequiredSnackBar(context);
    return;
  }

  await showAlertDialog<void>(
    context: context,
    dialog: const _BuddyInviteCodeDialog(),
  );
}

Future<void> _showBuddyInviteCodeInputDialog({
  required BuildContext context,
  required WidgetRef ref,
}) async {
  final canFetchCurrentLocation = await ref
      .read(createBuddyByInviteCodeActionProvider.notifier)
      .canFetchCurrentLocation();
  if (!context.mounted) {
    return;
  }

  if (!canFetchCurrentLocation) {
    _showBuddyLocationRequiredSnackBar(context);
    return;
  }

  await showAlertDialog<void>(
    context: context,
    dialog: const _BuddyInviteCodeInputDialog(),
  );
}

Future<void> _showDeleteBuddyConfirmDialog({
  required BuildContext context,
  required WidgetRef ref,
}) {
  return showAlertDialog<void>(
    context: context,
    barrierDismissible: false,
    dialog: const _DeleteBuddyConfirmDialog(),
  );
}

void _showBuddyLocationRequiredSnackBar(BuildContext context) {
  showAppSuccessSnackBar(
    context,
    message: context.t.home.buddy.locationPermissionRequired,
    variant: AppSuccessSnackBarVariant.error,
  );
}

class _BuddyInviteCodeDialog extends HookConsumerWidget {
  const _BuddyInviteCodeDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actionState = ref.watch(createMyInviteCodeActionProvider);
    final inviteCode = actionState.asData?.value;
    final error = actionState.asError;

    useEffect(() {
      Future<void>.microtask(
        () => ref.read(createMyInviteCodeActionProvider.notifier).run(),
      );
      return null;
    }, const []);

    return _BuddyDialogFrame(
      title: context.t.home.buddy.inviteCode.title,
      message: context.t.home.buddy.inviteCode.description,
      actions: [
        if (inviteCode != null || error != null)
          Row(
            children: [
              Expanded(
                child: AlertDialogSecondaryButton(
                  label: context.t.common.close,
                  onPressed: actionState.isLoading
                      ? null
                      : () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: PrimaryButton(
                  label: context.t.home.buddy.inviteCode.refresh,
                  height: 56,
                  isLoading: actionState.isLoading,
                  onPressed: () =>
                      ref.read(createMyInviteCodeActionProvider.notifier).run(),
                ),
              ),
            ],
          )
        else
          AlertDialogSecondaryButton(
            label: context.t.common.close,
            onPressed: () => Navigator.of(context).pop(),
          ),
      ],
      children: [
        if (actionState.isLoading && inviteCode == null)
          _BuddyDialogProgress(message: context.t.home.buddy.inviteCode.loading)
        else if (error != null)
          _BuddyDialogInlineError(
            message: _resolveBuddyActionErrorMessage(context, error.error),
          )
        else if (inviteCode != null)
          _BuddyInviteCodeContent(inviteCode: inviteCode),
      ],
    );
  }
}

class _BuddyInviteCodeContent extends StatelessWidget {
  const _BuddyInviteCodeContent({required this.inviteCode});

  final BuddyInviteCode inviteCode;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final isExpired = DateTime.now().isAfter(inviteCode.expiresAt);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.errorPlateSurface,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: colors.surfaceBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox.square(
              dimension: 184,
              child: PrettyQrView.data(
                data: inviteCode.code,
                errorCorrectLevel: QrErrorCorrectLevel.M,
                decoration: const PrettyQrDecoration(
                  quietZone: PrettyQrQuietZone.modules(2),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          inviteCode.code,
          textAlign: TextAlign.center,
          style: theme.textTheme.headlineLarge?.copyWith(
            color: colors.heading,
            fontSize: 34,
            letterSpacing: 6,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          isExpired
              ? context.t.home.buddy.inviteCode.expired
              : context.t.home.buddy.inviteCode.expiresAt(
                  time: _formatInviteCodeExpiresAt(inviteCode.expiresAt),
                ),
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: isExpired
                ? colors.statusDangerForeground
                : colors.heading.withValues(alpha: 0.66),
            fontSize: 13,
            height: 1.35,
          ),
        ),
      ],
    );
  }
}

class _BuddyInviteCodeInputDialog extends HookConsumerWidget {
  const _BuddyInviteCodeInputDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = useTextEditingController();
    final showScanner = useState(false);
    final localError = useState<String?>(null);
    final actionState = ref.watch(createBuddyByInviteCodeActionProvider);
    final actionError = actionState.asError;
    final inlineError =
        localError.value ??
        (actionError == null
            ? null
            : _resolveBuddyActionErrorMessage(context, actionError.error));

    Future<void> submit() async {
      final code = _normalizeInviteCode(controller.text);
      if (code.isEmpty) {
        localError.value = context.t.home.buddy.inviteCodeInput.errors.empty;
        return;
      }
      if (code.length != _buddyInviteCodeLength) {
        localError.value = context.t.home.buddy.inviteCodeInput.errors.invalid;
        return;
      }

      localError.value = null;
      final buddy = await ref
          .read(createBuddyByInviteCodeActionProvider.notifier)
          .run(code: code);
      if (!context.mounted || buddy == null) {
        return;
      }

      Navigator.of(context).pop();
    }

    void updateCode(String value) {
      final normalized = _normalizeInviteCode(value);
      if (controller.text != normalized) {
        controller.value = TextEditingValue(
          text: normalized,
          selection: TextSelection.collapsed(offset: normalized.length),
        );
      }
      localError.value = null;
      ref.read(createBuddyByInviteCodeActionProvider.notifier).clearError();
    }

    return _BuddyDialogFrame(
      title: context.t.home.buddy.inviteCodeInput.title,
      message: context.t.home.buddy.inviteCodeInput.description,
      actions: [
        Row(
          children: [
            Expanded(
              child: AlertDialogSecondaryButton(
                label: context.t.common.cancel,
                onPressed: actionState.isLoading
                    ? null
                    : () => Navigator.of(context).pop(),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: PrimaryButton(
                label: context.t.home.buddy.inviteCodeInput.submit,
                height: 56,
                isLoading: actionState.isLoading,
                onPressed: () => unawaited(submit()),
              ),
            ),
          ],
        ),
      ],
      children: [
        AppTextField(
          label: context.t.home.buddy.inviteCodeInput.label,
          hintText: context.t.home.buddy.inviteCodeInput.hint,
          controller: controller,
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.characters,
          autocorrect: false,
          enableSuggestions: false,
          prefixIcon: const Icon(Icons.pin_outlined),
          enabled: !actionState.isLoading,
          inputFormatters: [
            FilteringTextInputFormatter.allow(RegExp(r'[0-9A-Fa-f]')),
            LengthLimitingTextInputFormatter(_buddyInviteCodeLength),
          ],
          onChanged: updateCode,
          onSubmitted: (_) => unawaited(submit()),
        ),
        const SizedBox(height: 10),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: actionState.isLoading
                ? null
                : () => showScanner.value = !showScanner.value,
            icon: Icon(
              showScanner.value
                  ? Icons.qr_code_scanner_rounded
                  : Icons.photo_camera_outlined,
              size: 18,
            ),
            label: Text(
              showScanner.value
                  ? context.t.home.buddy.inviteCodeInput.hideScanner
                  : context.t.home.buddy.inviteCodeInput.openScanner,
            ),
          ),
        ),
        if (showScanner.value) ...[
          const SizedBox(height: 10),
          _BuddyQrScanner(
            onCodeDetected: (code) {
              controller.value = TextEditingValue(
                text: code,
                selection: TextSelection.collapsed(offset: code.length),
              );
              localError.value = null;
              showScanner.value = false;
              ref
                  .read(createBuddyByInviteCodeActionProvider.notifier)
                  .clearError();
            },
            onInvalidCode: () {
              localError.value =
                  context.t.home.buddy.inviteCodeInput.errors.invalid;
            },
          ),
        ],
        if (inlineError != null) ...[
          const SizedBox(height: 12),
          _BuddyDialogInlineError(message: inlineError),
        ],
      ],
    );
  }
}

class _BuddyQrScanner extends HookWidget {
  const _BuddyQrScanner({
    required this.onCodeDetected,
    required this.onInvalidCode,
  });

  final ValueChanged<String> onCodeDetected;
  final VoidCallback onInvalidCode;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final scannerController = useMemoized(
      () => MobileScannerController(
        formats: const [BarcodeFormat.qrCode],
      ),
    );
    final hasDetectedCode = useRef(false);

    useEffect(() {
      return () => unawaited(scannerController.dispose());
    }, [scannerController]);

    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: colors.heading.withValues(alpha: 0.08),
          border: Border.all(
            color: colors.brandPrimary.withValues(alpha: 0.16),
          ),
        ),
        child: SizedBox(
          height: 220,
          child: MobileScanner(
            controller: scannerController,
            onDetect: (capture) {
              if (hasDetectedCode.value) {
                return;
              }

              final rawValue = _firstScannedRawValue(capture);
              final code = _normalizeInviteCode(rawValue ?? '');
              if (code.length != _buddyInviteCodeLength) {
                onInvalidCode();
                return;
              }

              hasDetectedCode.value = true;
              onCodeDetected(code);
            },
          ),
        ),
      ),
    );
  }
}

class _DeleteBuddyConfirmDialog extends ConsumerWidget {
  const _DeleteBuddyConfirmDialog();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final actionState = ref.watch(deleteMyBuddyActionProvider);

    return ConfirmAlertDialogSheet.error(
      title: context.t.home.buddy.unlinkConfirm.title,
      message: context.t.home.buddy.unlinkConfirm.description,
      cancelLabel: context.t.common.cancel,
      onCancelPressed: () => Navigator.of(context).pop(),
      confirmLabel: context.t.home.buddy.unlink,
      isConfirmLoading: actionState.isLoading,
      onConfirmPressed: () async {
        final deleted = await ref
            .read(deleteMyBuddyActionProvider.notifier)
            .run();
        if (!context.mounted || !deleted) {
          return;
        }

        Navigator.of(context).pop();
      },
    );
  }
}

class _BuddyDialogFrame extends StatelessWidget {
  const _BuddyDialogFrame({
    required this.title,
    required this.message,
    required this.children,
    required this.actions,
  });

  final String title;
  final String message;
  final List<Widget> children;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final bodyText = theme.textTheme.bodyLarge ?? const TextStyle(fontSize: 16);

    return Dialog(
      backgroundColor: colors.transparent,
      surfaceTintColor: colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 384),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: colors.backgroundTop,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: colors.heading.withValues(alpha: 0.06),
                blurRadius: 40,
                offset: const Offset(0, 24),
                spreadRadius: -4,
              ),
            ],
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(28),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: bodyText.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      height: 1.35,
                      color: colors.heading,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: bodyText.copyWith(
                      height: 1.5,
                      color: colors.heading.withValues(alpha: 0.78),
                    ),
                  ),
                  const SizedBox(height: 24),
                  ...children,
                  const SizedBox(height: 28),
                  ...actions,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BuddyDialogProgress extends StatelessWidget {
  const _BuddyDialogProgress({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation(colors.brandPrimary),
        ),
        const SizedBox(height: 16),
        Text(
          message,
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: colors.heading.withValues(alpha: 0.72),
            height: 1.45,
          ),
        ),
      ],
    );
  }
}

class _BuddyDialogInlineError extends StatelessWidget {
  const _BuddyDialogInlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.statusDangerSurface.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: colors.statusDangerForeground.withValues(alpha: 0.16),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.info_outline_rounded,
              size: 18,
              color: colors.statusDangerForeground,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                message,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: colors.heading.withValues(alpha: 0.78),
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _resolveBuddyActionErrorMessage(BuildContext context, Object error) {
  return switch (error) {
    DeviceLocationException(:final reason) => switch (reason) {
      DeviceLocationFailureReason.permissionDenied =>
        context.t.home.buddy.inviteCodeInput.errors.locationPermission,
      DeviceLocationFailureReason.serviceDisabled =>
        context.t.home.buddy.inviteCodeInput.errors.locationService,
      DeviceLocationFailureReason.timeout =>
        context.t.home.buddy.inviteCodeInput.errors.locationTimeout,
      DeviceLocationFailureReason.unavailable =>
        context.t.home.buddy.inviteCodeInput.errors.locationUnavailable,
    },
    RequestCanceledException _ =>
      context.t.common.errorMessages.requestCanceled,
    ValidationException _ =>
      context.t.home.buddy.inviteCodeInput.errors.invalid,
    DomainException _ =>
      context.t.home.buddy.inviteCodeInput.errors.unavailable,
    _ => resolveErrorMessage(error),
  };
}

String _normalizeInviteCode(String value) {
  return value.toUpperCase().replaceAll(RegExp(r'[^0-9A-F]'), '');
}

String? _firstScannedRawValue(BarcodeCapture capture) {
  for (final barcode in capture.barcodes) {
    final rawValue = barcode.rawValue;
    if (rawValue != null) {
      return rawValue;
    }
  }

  return null;
}

String _formatInviteCodeExpiresAt(DateTime expiresAt) {
  final localExpiresAt = expiresAt.toLocal();
  String twoDigits(int value) => value.toString().padLeft(2, '0');

  return '${localExpiresAt.month}/${localExpiresAt.day} '
      '${twoDigits(localExpiresAt.hour)}:${twoDigits(localExpiresAt.minute)}';
}

const _buddyInviteCodeLength = 6;
