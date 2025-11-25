import 'package:flutter/material.dart';
import 'package:Aselen/tools/theme.dart';
import 'package:Aselen/tools/buttons.dart';
import 'package:Aselen/tools/forms.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'screen_home.dart';
import 'screen_register.dart';

class LoginScreen extends StatefulWidget {
  static const String id = 'login_screen';
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final emailController = TextEditingController(text: '');
  final passwordController = TextEditingController(text: '');
  final GoogleSignIn _googleSignIn = GoogleSignIn();

  bool _isLoading = false;
  String _errorMessage = '';

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  void _loginWithEmail() async {
    if (emailController.text.isEmpty || passwordController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Email dan Password harus diisi.';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final navigator = Navigator.of(context);

    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text,
        password: passwordController.text,
      );
      // Jika berhasil, navigasi ke home
      navigator.pushNamedAndRemoveUntil(HomeScreen.id, (route) => false);
    } on FirebaseAuthException catch (e) {
      String message;
      if (e.code == 'user-not-found' ||
          e.code == 'wrong-password' ||
          e.code == 'invalid-credential') {
        message = 'Email atau password salah.';
      } else {
        message = 'Terjadi kesalahan. Silakan coba lagi.';
      }
      setState(() {
        _errorMessage = message;
      });
    } finally {
      // Pastikan loading indicator selalu dimatikan
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  // --- FUNGSI LOGIN DENGAN GOOGLE (DIPERBARUI) ---
  void _loginWithGoogle() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final navigator = Navigator.of(context);

    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        // Pengguna membatalkan login
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;
      final OAuthCredential credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // 1. Login ke Firebase dan dapatkan UserCredential
      final UserCredential userCredential = await FirebaseAuth.instance
          .signInWithCredential(credential);
      final User? user = userCredential.user;

      if (user != null) {
        // 2. Cek apakah data user sudah ada di Firestore
        final DocumentSnapshot userDoc =
            await FirebaseFirestore.instance
                .collection('users')
                .doc(user.uid)
                .get();

        // 3. Jika tidak ada, buat dokumen baru
        if (!userDoc.exists) {
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .set({
                'username': user.displayName, // Ambil nama dari akun Google
                'email': user.email, // Ambil email dari akun Google
                'createdAt': Timestamp.now(),
              });
        }
      }

      // 4. Navigasi ke halaman utama
      navigator.pushNamedAndRemoveUntil(HomeScreen.id, (route) => false);
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Gagal login dengan Google. Coba lagi.';
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: blueColor,
      body: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        children: [
          Container(
            height: 270,
            width: 270,
            margin: const EdgeInsets.only(top: 10),
            decoration: const BoxDecoration(
              image: DecorationImage(image: AssetImage('assets/Logo_bg.png')),
            ),
          ),
          Text(
            'Login',
            style: blackTextStyle.copyWith(fontSize: 24, fontWeight: bold),
          ),
          Text(
            'Mohon login untuk melanjutkan',
            style: blackTextStyle.copyWith(fontSize: 16),
          ),
          const SizedBox(height: 20),
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(20),
              color: Colors.blue,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CustomFormField(
                  keyboardType: TextInputType.emailAddress,
                  title: 'Email Address',
                  controller: emailController,
                ),
                const SizedBox(height: 16),
                CustomFormField(
                  title: 'Password',
                  controller: passwordController,
                  obscureText: true,
                ),
                const SizedBox(height: 20),
                if (_errorMessage.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10.0),
                    child: Center(
                      child: Text(
                        _errorMessage,
                        style: const TextStyle(color: Colors.red, fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                if (_isLoading)
                  const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  )
                else
                  Column(
                    children: [
                      CustomFilledButton(
                        title: 'Login',
                        onPressed: _loginWithEmail,
                      ),
                      const SizedBox(height: 12),
                      const Divider(color: Colors.black),
                      const SizedBox(height: 12),
                      CustomFilledButton(
                        title: 'Login dengan Google',
                        icon: Image.asset('assets/Icon_google.png', width: 24),
                        onPressed: _loginWithGoogle,
                      ),
                    ],
                  ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          CustomTextButton(
            title: 'Create New Account',
            onPressed: () => Navigator.pushNamed(context, RegisterScreen.id),
          ),
        ],
      ),
    );
  }
}
