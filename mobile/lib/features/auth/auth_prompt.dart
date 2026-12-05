import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import 'login_page.dart';
import 'register_page.dart';

enum _AuthAction { login, register }

/// Prompts for authentication and reports whether the user signed in.
///
/// Returns `false` if the user cancels or continues as a guest.
Future<bool> promptSignIn(
  BuildContext context, {
  String message =
      'Sign in to save favorite routes, submit community reports, and manage '
      'your passenger profile.',
}) async {
  final action = await showModalBottomSheet<_AuthAction>(
    context: context,
    isScrollControlled: true,
    builder: (sheetContext) {
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 6, 20, 22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: AppColors.blueSoft,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.lock_outline_rounded,
                      color: AppColors.blue,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Sign in to continue',
                      style: Theme.of(sheetContext).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Text(message, style: Theme.of(sheetContext).textTheme.bodyMedium),
              const SizedBox(height: 18),
              FilledButton.icon(
                onPressed: () =>
                    Navigator.of(sheetContext).pop(_AuthAction.login),
                icon: const Icon(Icons.login_rounded, size: 19),
                label: const Text('Sign in'),
              ),
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: () =>
                    Navigator.of(sheetContext).pop(_AuthAction.register),
                icon: const Icon(Icons.person_add_alt_1_rounded, size: 19),
                label: const Text('Create a passenger account'),
              ),
              const SizedBox(height: 6),
              TextButton(
                onPressed: () => Navigator.of(sheetContext).pop(),
                child: const Text('Continue as guest'),
              ),
              const SizedBox(height: 4),
              Text(
                'Guest access remains read-only. Public registration creates a '
                'User account only; administrator access is never self-assigned.',
                textAlign: TextAlign.center,
                style: Theme.of(
                  sheetContext,
                ).textTheme.bodySmall?.copyWith(fontSize: 11),
              ),
            ],
          ),
        ),
      );
    },
  );

  if (!context.mounted || action == null) {
    return false;
  }
  if (action == _AuthAction.login) {
    final signedIn = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute<bool>(builder: (_) => const LoginPage()));
    return signedIn == true;
  } else {
    final registered = await Navigator.of(
      context,
    ).push<bool>(MaterialPageRoute<bool>(builder: (_) => const RegisterPage()));
    return registered == true;
  }
}
