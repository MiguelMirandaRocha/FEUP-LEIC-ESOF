import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:smart_byte/components/auth-page.dart';

// 1. A mock designed to do exactly ONE thing: fail with a duplicate email error.
class DuplicateEmailMockAuth extends MockFirebaseAuth {
  @override
  Future<UserCredential> createUserWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    // We force the error immediately. No counting, no waiting.
    throw FirebaseAuthException(code: 'email-already-in-use');
  }
}

// Mock desenhado para falhar no Login com credenciais inválidas
class InvalidCredentialMockAuth extends MockFirebaseAuth {
  @override
  Future<UserCredential> signInWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    // Forçamos o erro de credencial inválida instantaneamente
    throw FirebaseAuthException(code: 'invalid-credential');
  }
}

void main() {
  testWidgets('Should display error when signing up with an already registered email', (WidgetTester tester) async {
    // 2. Use our isolated error mock
    final mockAuth = DuplicateEmailMockAuth();

    await tester.pumpWidget(MaterialApp(
      home: AuthScreen(auth: mockAuth),
    ));

    await tester.pumpAndSettle();

    // 3. Switch to "Sign Up" mode
    await tester.tap(find.text("Don't have an account? Sign up"));
    await tester.pumpAndSettle();

    // 4. Find fields and enter credentials
    await tester.enterText(
      find.ancestor(of: find.byIcon(Icons.email), matching: find.byType(TextFormField)), 
      'test@example.com'
    );
    await tester.enterText(
      find.ancestor(of: find.byIcon(Icons.lock), matching: find.byType(TextFormField)), 
      'password123'
    );

    // 5. Tap "Sign Up" (This will instantly trigger our mock exception)
    await tester.tap(find.text('Sign Up'));
    
    // Pump once to trigger the async Firebase call
    await tester.pump();
    
    // Pump with a short duration to let the SnackBar animate onto the screen
    await tester.pump(const Duration(milliseconds: 100));

    // 6. Verify the exact text appears on screen
    expect(find.text('Error: The account already exists for that email.'), findsOneWidget);
  });


  testWidgets('Should display error for invalid email or password during login', (WidgetTester tester) async {
    // 1. Usamos o nosso mock focado no erro de login
    final mockAuth = InvalidCredentialMockAuth();

    await tester.pumpWidget(MaterialApp(
      home: AuthScreen(auth: mockAuth),
    ));

    await tester.pumpAndSettle();

    // Verificamos se estamos na tela de Login (o padrão inicial)
    expect(find.text('Welcome Back'), findsOneWidget);

    // 2. Encontramos os campos e inserimos credenciais erradas
    await tester.enterText(
      find.ancestor(of: find.byIcon(Icons.email), matching: find.byType(TextFormField)), 
      'wrong@example.com'
    );
    await tester.enterText(
      find.ancestor(of: find.byIcon(Icons.lock), matching: find.byType(TextFormField)), 
      'wrongpassword'
    );

    // 3. Clicamos em "Login" (Isso vai disparar nossa exceção instantaneamente)
    final loginButton = find.widgetWithText(ElevatedButton, 'Login');
    
    await tester.tap(loginButton);
    // Pump para registrar o clique e disparar a função async
    await tester.pump();
    
    // Pump com uma pequena duração para a animação da SnackBar aparecer na tela
    await tester.pump(const Duration(milliseconds: 100));

    // 4. Verificamos se o texto exato de erro aparece na tela
    expect(find.text('Error: Invalid email or password.'), findsOneWidget);
  });
}