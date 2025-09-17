import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

final GoogleSignIn _googleSignIn = GoogleSignIn(
  scopes: <String>[
    'email',
    'https://www.googleapis.com/auth/drive.file',
  ],
);

class TestGoogleSignInScreen extends StatefulWidget {
  const TestGoogleSignInScreen({super.key});

  @override
  State<TestGoogleSignInScreen> createState() => _TestGoogleSignInScreenState();
}

class _TestGoogleSignInScreenState extends State<TestGoogleSignInScreen> {
  GoogleSignInAccount? _user;

  Future<void> _handleSignIn() async {
    try {
      final user = await _googleSignIn.signIn();
      setState(() {
        _user = user;
      });
    } catch (error) {
      print("Sign in failed: $error");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Google Sign-In Test")),
      body: Center(
        child: _user == null
            ? ElevatedButton(
          onPressed: _handleSignIn,
          child: const Text("Sign in with Google"),
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text("Signed in as: ${_user!.email}"),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () async {
                await _googleSignIn.signOut();
                setState(() {
                  _user = null;
                });
              },
              child: const Text("Sign out"),
            ),
          ],
        ),
      ),
    );
  }
}
