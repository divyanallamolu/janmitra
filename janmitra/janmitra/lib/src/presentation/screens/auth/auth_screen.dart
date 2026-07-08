import 'package:flutter/material.dart';
import 'package:janmitra_ai/l10n/app_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:janmitra_ai/src/domain/repositories/auth_repository.dart';
import 'package:janmitra_ai/src/presentation/providers/app_providers.dart';
import 'package:janmitra_ai/src/presentation/screens/common/base_screen_scaffold.dart';
import 'package:janmitra_ai/src/presentation/widgets/common/glass_card.dart';
import 'package:janmitra_ai/src/presentation/widgets/common/primary_button.dart';

class AuthScreen extends ConsumerWidget {
  const AuthScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppLocalizations l10n = AppLocalizations.of(context)!;
    final AuthRepository repository = ref.watch(authRepositoryProvider);

    return BaseScreenScaffold(
      title: l10n.authTitle,
      child: GlassCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text('Sign in to continue', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            PrimaryButton(
              label: 'Continue as Citizen',
              icon: Icons.person_outline_rounded,
              onPressed: () async {
                await repository.signInAnonymously();
                if (context.mounted) {
                  context.go('/citizen');
                }
              },
            ),
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () async {
                await repository.signInAnonymously();
                if (context.mounted) {
                  context.go('/mp');
                }
              },
              icon: const Icon(Icons.admin_panel_settings_rounded),
              label: const Text('Continue as MP (Demo)'),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size.fromHeight(52),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
