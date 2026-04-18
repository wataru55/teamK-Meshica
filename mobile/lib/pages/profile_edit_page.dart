import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/presentation/shared/page_background.dart';

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({super.key});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  static const _heroImagePath = 'assets/images/abematowers.jpg';

  late final TextEditingController _nameController;
  late final TextEditingController _bioController;
  late final TextEditingController _workInfoController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: '高橋 和');
    _bioController = TextEditingController(
      text:
          '美味しいランチを求めて街を歩くのが趣味です。'
          '和食とエスニック料理が特に好きです。'
          '新しい味に出会えるのを楽しみにしています。',
    );
    _workInfoController = TextEditingController(text: 'CyberAgent -> SGE');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _bioController.dispose();
    _workInfoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Scaffold(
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
            LayoutBuilder(
              builder: (context, constraints) {
                final bottomInset = MediaQuery.paddingOf(context).bottom;

                return SingleChildScrollView(
                  padding: EdgeInsets.only(bottom: bottomInset + 40),
                  child: Center(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                        maxWidth: 720,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _Header(
                            onBackPressed: () => Navigator.maybePop(context),
                            onSavePressed: () {
                              ScaffoldMessenger.of(context)
                                ..hideCurrentSnackBar()
                                ..showSnackBar(
                                  const SnackBar(
                                    content: Text('プロフィールを保存しました'),
                                  ),
                                );
                            },
                          ),
                          const SizedBox(height: 16),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                const _ProfilePhotoSection(
                                  imageAssetPath: _heroImagePath,
                                ),
                                const SizedBox(height: 44),
                                _FormSection(
                                  title: 'プロフィール',
                                  children: [
                                    _ProfileField(
                                      label: 'NAME',
                                      controller: _nameController,
                                    ),
                                    _ProfileField(
                                      label: 'BIO',
                                      controller: _bioController,
                                      isMultiline: true,
                                      minLines: 4,
                                      maxLines: 6,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 40),
                                _FormSection(
                                  title: '勤務情報',
                                  children: [
                                    _ProfileField(
                                      label: '所属',
                                      controller: _workInfoController,
                                      icon: Icons.apartment_outlined,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onBackPressed, required this.onSavePressed});

  final VoidCallback onBackPressed;
  final VoidCallback onSavePressed;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final topInset = MediaQuery.paddingOf(context).top;

    return Container(
      padding: EdgeInsets.fromLTRB(12, topInset + 12, 16, 16),
      child: Row(
        children: [
          IconButton(
            onPressed: onBackPressed,
            icon: Icon(
              Icons.arrow_back_rounded,
              color: colors.brandPrimary,
              size: 22,
            ),
          ),
          Expanded(
            child: Text(
              '編集',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyLarge?.copyWith(
                color: const Color(0xFF4D212A),
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          TextButton(
            onPressed: onSavePressed,
            style: TextButton.styleFrom(
              foregroundColor: colors.brandPrimary,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              textStyle: theme.textTheme.bodyLarge?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w700,
              ),
            ),
            child: const Text('保存'),
          ),
        ],
      ),
    );
  }
}

class _ProfilePhotoSection extends StatelessWidget {
  const _ProfilePhotoSection({required this.imageAssetPath});

  final String imageAssetPath;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;

    return Column(
      children: [
        Container(
          constraints: const BoxConstraints(maxWidth: 320),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.white, width: 4),
            boxShadow: [
              BoxShadow(
                color: colors.heading.withValues(alpha: 0.1),
                blurRadius: 24,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 1,
              child: Image.asset(imageAssetPath, fit: BoxFit.cover),
            ),
          ),
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () {},
          icon: const Icon(Icons.camera_alt_outlined, size: 18),
          label: const Text('写真を選択'),
          style: FilledButton.styleFrom(
            backgroundColor: colors.brandPrimary,
            foregroundColor: colors.onBrandPrimary,
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            minimumSize: const Size(0, 44),
            textStyle: Theme.of(context).textTheme.bodyLarge?.copyWith(
              color: colors.onBrandPrimary,
              fontSize: 14,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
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

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.label,
    required this.controller,
    this.icon,
    this.isMultiline = false,
    this.minLines,
    this.maxLines,
  });

  final String label;
  final TextEditingController controller;
  final IconData? icon;
  final bool isMultiline;
  final int? minLines;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);
    final multilineBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide.none,
    );
    final multilineFocusedBorder = OutlineInputBorder(
      borderRadius: BorderRadius.circular(24),
      borderSide: BorderSide(color: colors.brandPrimary),
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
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
          Container(
            width: double.infinity,
            decoration: BoxDecoration(
              color: colors.surfaceMuted,
              borderRadius: BorderRadius.circular(isMultiline ? 24 : 999),
            ),
            child: TextField(
              controller: controller,
              minLines: minLines,
              maxLines: maxLines ?? (isMultiline ? 6 : 1),
              keyboardType: isMultiline
                  ? TextInputType.multiline
                  : TextInputType.text,
              style: theme.textTheme.bodyLarge,
              decoration: InputDecoration(
                prefixIcon: icon == null
                    ? null
                    : Padding(
                        padding: const EdgeInsets.only(left: 18, right: 10),
                        child: Icon(icon, size: 22),
                      ),
                prefixIconConstraints: icon == null
                    ? null
                    : const BoxConstraints(minWidth: 52, minHeight: 64),
                border: isMultiline ? multilineBorder : null,
                enabledBorder: isMultiline ? multilineBorder : null,
                focusedBorder: isMultiline ? multilineFocusedBorder : null,
                contentPadding: isMultiline
                    ? const EdgeInsets.symmetric(horizontal: 24, vertical: 20)
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
