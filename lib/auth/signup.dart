import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../core/app_color.dart';
import '../ui/screens/home_screen.dart';
import 'login.dart';


class SignupPage extends StatefulWidget {
  @override
  State<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends State<SignupPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              "Sign Up",
              style: TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 32),
            TextField(
              controller: emailController,
              decoration: const InputDecoration(
                labelText: "Email",
                labelStyle: TextStyle(color: AppColors.textPrimary),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.button),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.button),
                ),
              ),
              style: const TextStyle(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: "Password",
                labelStyle: TextStyle(color: AppColors.textPrimary),
                enabledBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.button),
                ),
                focusedBorder: OutlineInputBorder(
                  borderSide: BorderSide(color: AppColors.button),
                ),
              ),
              style: const TextStyle(color: AppColors.textPrimary),
            ),
            const SizedBox(height: 24),
            isLoading
                ? const CircularProgressIndicator(color: AppColors.button)
                : ElevatedButton(
              onPressed: () async {
                setState(() => isLoading = true);
                try {
                  await FirebaseAuth.instance
                      .createUserWithEmailAndPassword(
                      email: emailController.text.trim(),
                      password: passwordController.text.trim());
                  Navigator.pushReplacement(
                    context,
                    MaterialPageRoute(builder: (_) => HomePage()),
                  );
                } on FirebaseAuthException catch (e) {
                  String message = '';
                  if (e.code == 'weak-password') {
                    message = 'The password is too weak.';
                  } else if (e.code == 'email-already-in-use') {
                    message = 'This email is already in use.';
                  } else {
                    message = e.message ?? 'Signup failed.';
                  }
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text(message)),
                  );
                } finally {
                  setState(() => isLoading = false);
                }
              },
              child: const Text("Sign Up"),
            ),
            const SizedBox(height: 16),
            TextButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => LoginPage()),
                );
              },
              child: const Text(
                "Already have an account? Login",
                style: TextStyle(color: AppColors.button),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
