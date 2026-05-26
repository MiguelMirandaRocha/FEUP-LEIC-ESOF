import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../theme/app_theme.dart';

enum _FeedbackTone { success, error, warning }

class AuthScreen extends StatefulWidget {
  final FirebaseAuth? auth;
  const AuthScreen({super.key, this.auth});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();

  String _email = '';
  String _password = '';
  bool _isLoginMode = true;
  bool _isPasswordVisible = false;

  bool _isLoading = false;

  void _showFeedback(String message, _FeedbackTone tone) {
    if (!mounted) return;
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final sem = theme.extension<AppSemantics>()!;
    late final Color bg;
    late final Color fg;
    switch (tone) {
      case _FeedbackTone.success:
        bg = sem.success;
        fg = sem.onSuccess;
      case _FeedbackTone.error:
        bg = cs.error;
        fg = cs.onError;
      case _FeedbackTone.warning:
        bg = sem.warning;
        fg = sem.onWarning;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: TextStyle(color: fg)),
        backgroundColor: bg,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();

      FocusScope.of(context).unfocus();

      setState(() => _isLoading = true);
      try {
        final authInstance = widget.auth ?? FirebaseAuth.instance;
        if (_isLoginMode) {
          await authInstance.signInWithEmailAndPassword(
            email: _email,
            password: _password,
          );
          if (mounted) {
            _showFeedback('Sessão iniciada com sucesso.', _FeedbackTone.success);
          }
        } else {
          UserCredential userCredential = await authInstance.createUserWithEmailAndPassword(
            email: _email,
            password: _password,
          );

          await userCredential.user?.sendEmailVerification();

          if (mounted) {
            _showFeedback(
              'Registo concluído! Verifica o teu email para ativar a conta.',
              _FeedbackTone.success,
            );
            setState(() {
              _isLoginMode = true;
              _formKey.currentState?.reset();
            });
          }
        }
      } on FirebaseAuthException catch (e) {
        String errorMessage = 'Falha na autenticação.';
        if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
          errorMessage = 'Email ou palavra-passe inválidos.';
        } else if (e.code == 'email-already-in-use') {
          errorMessage = 'Já existe uma conta com este email.';
        } else if (e.message != null) {
          errorMessage = e.message!;
        }
        if (mounted) _showFeedback(errorMessage, _FeedbackTone.error);
      } catch (e) {
        if (mounted) {
          _showFeedback('Ocorreu um erro inesperado: $e', _FeedbackTone.error);
        }
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  Future<void> _resendVerificationEmail() async {
    setState(() => _isLoading = true);
    try {
      final authInstance = widget.auth ?? FirebaseAuth.instance;
      await authInstance.currentUser?.sendEmailVerification();
      if (mounted) {
        _showFeedback('Email de verificação reenviado.', _FeedbackTone.success);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) {
        _showFeedback(e.message ?? 'Não foi possível enviar o email.', _FeedbackTone.error);
      }
    } catch (e) {
      if (mounted) {
        _showFeedback('Ocorreu um erro inesperado: $e', _FeedbackTone.error);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _checkVerificationStatus() async {
    setState(() => _isLoading = true);
    try {
      final authInstance = widget.auth ?? FirebaseAuth.instance;
      await authInstance.currentUser?.reload();
      if (authInstance.currentUser?.emailVerified == true) {
        if (mounted) {
          _showFeedback('Email verificado com sucesso!', _FeedbackTone.success);
        }
      } else {
        if (mounted) {
          _showFeedback(
            'O email ainda não foi verificado. Consulta a tua caixa de entrada.',
            _FeedbackTone.warning,
          );
        }
      }
    } catch (e) {
      if (mounted) {
        _showFeedback('Ocorreu um erro inesperado: $e', _FeedbackTone.error);
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final authInstance = widget.auth ?? FirebaseAuth.instance;
    final currentUser = authInstance.currentUser;
    final isAwaitingVerification = currentUser != null && !currentUser.emailVerified;

    if (isAwaitingVerification) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Verificar email'),
          actions: [
            IconButton(
              icon: const Icon(Icons.logout),
              onPressed: () {
                authInstance.signOut();
              },
            ),
          ],
        ),
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Verificação necessária',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Para continuar, verifica o teu email. Enviámos um link de confirmação para o endereço indicado.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16),
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                        ),
                        onPressed: _isLoading ? null : _checkVerificationStatus,
                        child: _isLoading
                            ? SizedBox(
                                height: 24,
                                width: 24,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              )
                            : const Text('Já verifiquei o meu email'),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: _isLoading ? null : _resendVerificationEmail,
                      child: const Text('Reenviar email'),
                    ),
                    TextButton(
                      onPressed: _isLoading
                          ? null
                          : () async {
                              try {
                                await authInstance.signOut();
                              } catch (e) {
                                if (mounted) {
                                  _showFeedback('Erro ao terminar sessão: $e', _FeedbackTone.error);
                                }
                              }
                            },
                      child: const Text('Cancelar / Sair'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final titleText = _isLoginMode ? 'Bem-vindo de volta' : 'Criar conta';
    final buttonText = _isLoginMode ? 'Entrar' : 'Registar';
    final toggleActionText =
        _isLoginMode ? 'Não tens conta? Regista-te' : 'Já tens conta? Inicia sessão';

    return Scaffold(
      appBar: AppBar(
        title: Text(_isLoginMode ? 'Entrar' : 'Registo'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24.0),
            child: Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        titleText,
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 24),
                      TextFormField(
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email),
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Indica um email';
                          }
                          final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                          if (!emailRegExp.hasMatch(value)) {
                            return 'Indica um email válido';
                          }
                          return null;
                        },
                        onSaved: (value) {
                          _email = value!.trim();
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        decoration: InputDecoration(
                          labelText: 'Palavra-passe',
                          prefixIcon: const Icon(Icons.lock),
                          border: const OutlineInputBorder(),
                          suffixIcon: IconButton(
                            icon: Icon(_isPasswordVisible ? Icons.visibility : Icons.visibility_off),
                            onPressed: () {
                              setState(() {
                                _isPasswordVisible = !_isPasswordVisible;
                              });
                            },
                          ),
                        ),
                        obscureText: !_isPasswordVisible,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Indica a palavra-passe';
                          }
                          if (value.length < 6) {
                            return 'A palavra-passe deve ter pelo menos 6 caracteres';
                          }
                          return null;
                        },
                        onSaved: (value) {
                          _password = value!.trim();
                        },
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          onPressed: _isLoading ? null : _submitForm,
                          child: _isLoading
                              ? SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Theme.of(context).colorScheme.primary,
                                  ),
                                )
                              : Text(buttonText),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextButton(
                        onPressed: () {
                          setState(() {
                            _isLoginMode = !_isLoginMode;
                          });
                        },
                        child: Text(toggleActionText),
                      )
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
