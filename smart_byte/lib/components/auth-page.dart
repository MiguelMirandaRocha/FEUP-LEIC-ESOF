import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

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

  void _submitForm() async {
    if (_formKey.currentState!.validate()) {
      _formKey.currentState!.save();
      
      // Dismiss keyboard
      FocusScope.of(context).unfocus();

      setState(() => _isLoading = true);
      try {
        final authInstance = widget.auth ?? FirebaseAuth.instance;
        if (_isLoginMode) {
          await authInstance.signInWithEmailAndPassword(
            email: _email,
            password: _password,
          );
          if (mounted) _showMessage('User logged in successfully!', Colors.green);
        } else {
          UserCredential userCredential = await authInstance.createUserWithEmailAndPassword(
            email: _email,
            password: _password,
          );
          
          await userCredential.user?.sendEmailVerification();
          
          if (mounted) {
            _showMessage('Successful registration! Please verify your email.', Colors.green);
            setState(() {
              _isLoginMode = true; 
              _formKey.currentState?.reset(); 
            });
          }
        }
      } on FirebaseAuthException catch (e) {
        String errorMessage = 'Authentication failed.';
        if (e.code == 'user-not-found' || e.code == 'wrong-password' || e.code == 'invalid-credential') {
          errorMessage = 'Error: Invalid email or password.';
        } else if (e.code == 'email-already-in-use') {
          errorMessage = 'Error: The account already exists for that email.';
        } else if (e.message != null) {
          errorMessage = e.message!;
        }
        if (mounted) _showMessage(errorMessage, Colors.red);
      } catch (e) {
        if (mounted) _showMessage('An unexpected error occurred: $e', Colors.red);
      } finally {
        if (mounted) setState(() => _isLoading = false);
      }
    }
  }

  void _showMessage(String text, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(text),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _resendVerificationEmail() async {
    setState(() => _isLoading = true);
    try {
      final authInstance = widget.auth ?? FirebaseAuth.instance;
      await authInstance.currentUser?.sendEmailVerification();
      if (mounted) {
        _showMessage('Verification email sent!', Colors.green);
      }
    } on FirebaseAuthException catch (e) {
      if (mounted) _showMessage(e.message ?? 'Failed to send email.', Colors.red);
    } catch (e) {
      if (mounted) _showMessage('An unexpected error occurred: $e', Colors.red);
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
        if (mounted) _showMessage('Email verified successfully!', Colors.green);
      } else {
        if (mounted) _showMessage('Email not verified yet. Please check your inbox.', Colors.orange);
      }
    } catch (e) {
      if (mounted) _showMessage('An unexpected error occurred: $e', Colors.red);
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
          title: const Text('Verify Email'),
          backgroundColor: Theme.of(context).colorScheme.inversePrimary,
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
                      'Verification Required',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'Please verify your email to continue. We have sent a verification link to your email address.',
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
                            ? const SizedBox(height: 24, width: 24, child: CircularProgressIndicator(strokeWidth: 2)) 
                            : const Text("I've verified my email"),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextButton(
                      onPressed: _isLoading ? null : _resendVerificationEmail,
                      child: const Text('Resend Email'),
                    ),
                    TextButton(
                      onPressed: _isLoading ? null : () async {
                        try {
                          await authInstance.signOut();
                        } catch (e) {
                          if (mounted) _showMessage('Error signing out: $e', Colors.red);
                        }
                      },
                      child: const Text('Cancel / Sign Out'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final titleText = _isLoginMode ? 'Welcome Back' : 'Create Account';
    final buttonText = _isLoginMode ? 'Login' : 'Sign Up';
    final toggleActionText = _isLoginMode ? "Don't have an account? Sign up" : "Already have an account? Login";

    return Scaffold(
      appBar: AppBar(
        title: Text(_isLoginMode ? 'Login' : 'Register'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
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
                          labelText: 'Email Address',
                          prefixIcon: Icon(Icons.email),
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.emailAddress,
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter an email';
                          }
                          final emailRegExp = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
                          if (!emailRegExp.hasMatch(value)) {
                            return 'Please enter a valid email address';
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
                          labelText: 'Password',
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
                            return 'Please enter a password';
                          }
                          if (value.length < 6) {
                            return 'Password must be at least 6 characters';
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
                              ? const SizedBox(
                                  height: 24, 
                                  width: 24, 
                                  child: CircularProgressIndicator(strokeWidth: 2)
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
