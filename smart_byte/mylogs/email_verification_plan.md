# Implement Email Verification

We need to add email verification to the authentication flow.

> [!WARNING]
> Firebase Authentication natively supports sending verification **links** to users, it does **not** natively support sending a **6-digit PIN** via email without custom backend infrastructure (e.g. Firebase Cloud Functions with a 3rd party email service like SendGrid, or a frontend email service like EmailJS). 

Because of this limitation, I propose two possible paths. Please review the options below and let me know how you would like to proceed.

## Option 1: Native Firebase Approach (Recommended)
Instead of a 6-digit PIN, we use Firebase's native `sendEmailVerification()` which sends an email with a clickable link.

**Proposed Changes:**
1. **[MODIFY] `lib/components/auth-page.dart`**:
   - After a successful Sign In / Sign Up, we check `FirebaseAuth.instance.currentUser?.emailVerified`.
   - If `false`, we navigate to a new screen or show a module: "Please verify your email to continue. We have sent a verification link to your email."
   - We will include a "Resend Email" button.
   - Once the user clicks the link in their email, they can press "I've verified my email" in the app, which reloads the user state and lets them in.

## Option 2: 6-Digit PIN Approach (Custom Implementation)
If a 6-digit PIN is strictly required, we can simulate this entirely in the frontend using a service like **EmailJS**.

**Proposed Changes:**
1. **[MODIFY] `lib/components/auth-page.dart`**:
   - Create a UI state asking for a 6-digit PIN with a text input and a "Resend Email" button.
   - Generate a random 6-digit PIN in Dart.
   - To send the email containing the PIN, we will add the `http` package and use EmailJS REST API from the app itself.
   - Compare the user's text input to the internally generated PIN. If they match, we allow the user to proceed.
   
> [!IMPORTANT]
> If we go with **Option 2**, you will need to create a free account at [EmailJS](https://www.emailjs.com/) and provide us with your `service_id`, `template_id`, and `public_key` to wire it up.

## Verification Plan

### Automated Tests
- We will update `lib/tests/auth_acceptance_test.dart` to cover the new UI states (either showing the Email Verification message or the 6-digit PIN inputs).
- Run `flutter test lib/tests/auth_acceptance_test.dart` to ensure no regressions are introduced on the duplicate email exception.

### Manual Verification
1. Run the Flutter app locally via `flutter run`.
2. Attempt to login with an unverified email. Ensure the verification block appears.
3. Depending on the option chosen:
   - Click the link in the email and ensure the app registers it.
   - Enter the 6-digit PIN received in the email and ensure the app clears the block.
