import 'package:flutter/material.dart';
import 'package:meshica_mobile_app/core/theme/app_color_tokens.dart';
import 'package:meshica_mobile_app/presentation/shared/page_background.dart';

/// 実装していないページのプレースホルダとして使用するためのScaffold。
class PlaceholderPageScaffold extends StatelessWidget {
  const PlaceholderPageScaffold({
    required this.title,
    required this.description,
    this.actions = const <Widget>[],
    super.key,
  });

  final String title;
  final String description;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: colors.backgroundBase,
      body: MeshicaGradientBackground(
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 32, 24, 40),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 448),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineLarge?.copyWith(
                        color: colors.heading,
                        fontSize: 32,
                      ),
                    ),
                    const SizedBox(height: 16),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        color: colors.onBrandPrimary.withValues(alpha: 0.72),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: colors.surfaceBorder),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          description,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: colors.heading,
                            height: 1.6,
                          ),
                        ),
                      ),
                    ),
                    if (actions.isNotEmpty) ...[
                      const SizedBox(height: 32),
                      for (var index = 0; index < actions.length; index++) ...[
                        actions[index],
                        if (index < actions.length - 1)
                          const SizedBox(height: 12),
                      ],
                    ],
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
