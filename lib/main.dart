import 'dart:convert';
import 'dart:math';
import 'package:flutter/foundation.dart'; // For kIsWeb
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:telephony/telephony.dart';
import 'package:permission_handler/permission_handler.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});
  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: FullOtpApp(),
    );
  }
}

class FullOtpApp extends StatefulWidget {
  const FullOtpApp({super.key});
  @override
  State<FullOtpApp> createState() => _FullOtpAppState();
}

class _FullOtpAppState extends State<FullOtpApp> {
  final Telephony telephony = Telephony.instance;

  final TextEditingController emailController = TextEditingController();
  final TextEditingController mobileController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController otpController = TextEditingController();
  final TextEditingController newPasswordController = TextEditingController();

  final String serverUrl =
      "http://192.168.43.156/serviceProvider"; // Your PC IP

  int generatedOtp = 0;

  @override
  void initState() {
    super.initState();
    if (!kIsWeb) {
      Permission.sms.request();
    }
  }

  String formatMobile(String mobile) {
    mobile = mobile.replaceAll(RegExp(r'[^0-9]'), '');
    if (mobile.startsWith("0")) mobile = "63${mobile.substring(1)}";
    return mobile;
  }

  // 1️⃣ Create User
  Future<void> createUser() async {
    String email = emailController.text.trim();
    String mobile = formatMobile(mobileController.text);
    String password = passwordController.text;

    var response = await http.post(
      Uri.parse("$serverUrl/createUser.php"),
      body: {"eMail": email, "mobileNumber": mobile, "passwd": password},
    );

    var data = jsonDecode(response.body);
    showMessage(data["message"]);
  }

  // 2️⃣ Send OTP
  Future<void> sendOtp() async {
    String mobile = formatMobile(mobileController.text);
    generatedOtp = Random().nextInt(900000) + 100000;
    String message = "Your OTP is: $generatedOtp";

    if (kIsWeb) {
      // Web simulation
      showMessage("Simulated OTP for Web: $generatedOtp");
    } else {
      // Android real SMS
      try {
        await telephony.sendSms(to: mobile, message: message);

        await http.post(
          Uri.parse("$serverUrl/saveOtp.php"),
          body: {"mobileNumber": mobile, "otpNumber": generatedOtp.toString()},
        );

        showMessage("OTP sent via SIM successfully");
      } catch (e) {
        showMessage("Failed to send OTP");
        debugPrint(e.toString());
      }
    }
  }

  // 3️⃣ Verify OTP
  Future<void> verifyOtp() async {
    String mobile = formatMobile(mobileController.text);

    var response = await http.post(
      Uri.parse("$serverUrl/verifyOtp.php"),
      body: {"mobileNumber": mobile, "otpNumber": otpController.text},
    );

    var data = jsonDecode(response.body);
    showMessage(data["message"]);
  }

  // 4️⃣ Change Password
  Future<void> changePassword() async {
    String mobile = formatMobile(mobileController.text);

    var response = await http.post(
      Uri.parse("$serverUrl/changePassword.php"),
      body: {
        "mobileNumber": mobile,
        "otpNumber": otpController.text,
        "newPassword": newPasswordController.text,
      },
    );

    var data = jsonDecode(response.body);
    showMessage(data["message"]);
  }

  void showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Full SIM OTP App")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            const Text("Create Account",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(labelText: "Email"),
            ),
            TextField(
              controller: mobileController,
              decoration: const InputDecoration(labelText: "Mobile Number"),
            ),
            TextField(
              controller: passwordController,
              decoration: const InputDecoration(labelText: "Password"),
              obscureText: true,
            ),
            ElevatedButton(
              onPressed: createUser,
              child: const Text("Create User"),
            ),
            const Divider(height: 40),
            const Text("Send OTP",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            ElevatedButton(
              onPressed: sendOtp,
              child: Text(
                  kIsWeb ? "Simulate OTP (Web)" : "Send OTP via SIM (Android)"),
            ),
            const Divider(height: 40),
            const Text("Verify OTP",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextField(
              controller: otpController,
              decoration: const InputDecoration(labelText: "Enter OTP"),
            ),
            ElevatedButton(
              onPressed: verifyOtp,
              child: const Text("Verify OTP"),
            ),
            const Divider(height: 40),
            const Text("Change Password",
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            TextField(
              controller: newPasswordController,
              decoration: const InputDecoration(labelText: "New Password"),
              obscureText: true,
            ),
            ElevatedButton(
              onPressed: changePassword,
              child: const Text("Change Password"),
            ),
          ],
        ),
      ),
    );
  }
}
