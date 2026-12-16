import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:pantry/blocs/auth_cubit.dart';
import 'package:pantry/blocs/auth_state.dart';
import 'package:pantry/data/api_failure.dart';
import 'package:pantry/ui/widgets/login_form.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Connexion')),
      body: BlocConsumer<AuthCubit, AuthState>(
        listenWhen: (_, current) => current is AuthAuthenticated,
        listener: (context, _) {
          if (context.canPop()) {
            context.pop();
          } else {
            context.go('/');
          }
        },
        builder: (context, state) {
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 400),
                child: LoginForm(
                  busy: state is AuthLoading,
                  errorText: state is AuthError
                      ? _messageFor(state.failure)
                      : null,
                  onSubmit: (username, password) => unawaited(
                    context.read<AuthCubit>().signIn(username, password),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  String _messageFor(ApiFailure failure) {
    return switch (failure) {
      NetworkUnreachable() =>
        'Service injoignable. Vérifier la connexion, puis réessayer.',
      RequestTimeout() => 'Le service met trop de temps à répondre.',
      RateLimited(:final retryAfter) =>
        retryAfter == null
            ? 'Trop de requêtes. Réessayer dans un instant.'
            : 'Trop de requêtes. Réessayer dans ${retryAfter.inSeconds} s.',
      Unauthorized() => 'Identifiant ou mot de passe incorrect.',
      ServerFailure(:final statusCode) =>
        'Le service a répondu par une erreur ($statusCode).',
      MalformedResponse() => 'Réponse illisible du service.',
    };
  }
}
