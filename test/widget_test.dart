import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_app/main.dart';

void main() {
  testWidgets('Full OTP App Interaction Test', (WidgetTester tester) async {
    // Build the app
    await tester.pumpWidget(const MyApp());

    // Verify that the main headings exist
    expect(find.text("Create Account"), findsOneWidget);
    expect(find.text("Send OTP"), findsOneWidget);
    expect(find.text("Verify OTP"), findsOneWidget);
    expect(find.text("Change Password"), findsOneWidget);

    // --- Create User ---
    final emailField = find.byWidgetPredicate((widget) =>
        widget is TextField && widget.decoration?.labelText == "Email");
    final mobileField = find.byWidgetPredicate((widget) =>
        widget is TextField && widget.decoration?.labelText == "Mobile Number");
    final passwordField = find.byWidgetPredicate((widget) =>
        widget is TextField && widget.decoration?.labelText == "Password");
    final createUserButton = find.widgetWithText(ElevatedButton, "Create User");

    await tester.enterText(emailField, "testuser@gmail.com");
    await tester.enterText(mobileField, "09151234567");
    await tester.enterText(passwordField, "password123");
    await tester.tap(createUserButton);
    await tester.pumpAndSettle();

    // --- Send OTP ---
    final sendOtpButton = find.widgetWithText(ElevatedButton,
        kIsWeb ? "Simulate OTP (Web)" : "Send OTP via SIM (Android)");
    await tester.tap(sendOtpButton);
    await tester.pumpAndSettle();

    // Check snackbar for OTP message
    expect(find.byType(SnackBar), findsOneWidget);
    final snackBarText = find.descendant(
        of: find.byType(SnackBar), matching: find.textContaining("OTP"));
    expect(snackBarText, findsOneWidget);

    // --- Enter OTP and Verify ---
    final otpField = find.byWidgetPredicate((widget) =>
        widget is TextField && widget.decoration?.labelText == "Enter OTP");
    final verifyOtpButton = find.widgetWithText(ElevatedButton, "Verify OTP");

    // Simulate entering OTP (Web) or skip actual OTP sending for Android
    String testOtp = "123456"; // You can adjust for real backend testing
    await tester.enterText(otpField, testOtp);
    await tester.tap(verifyOtpButton);
    await tester.pumpAndSettle();

    // Check snackbar for verification result
    expect(find.byType(SnackBar), findsWidgets);

    // --- Enter new password and Change Password ---
    final newPassField = find.byWidgetPredicate((widget) =>
        widget is TextField && widget.decoration?.labelText == "New Password");
    final changePassButton =
        find.widgetWithText(ElevatedButton, "Change Password");

    await tester.enterText(newPassField, "newpassword123");
    await tester.tap(changePassButton);
    await tester.pumpAndSettle();

    // Check snackbar for password change result
    expect(find.byType(SnackBar), findsWidgets);
  });
}
