import 'package:flutter/material.dart';
import 'package:Aselen/tools/theme.dart';
import 'package:Aselen/tools/buttons.dart';
import 'package:Aselen/tools/forms.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'screen_login.dart';

class RegisterScreen extends StatefulWidget {
  static const String id = 'register_screen';
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final nameController = TextEditingController(text: '');
  final emailController = TextEditingController(text: '');
  final passwordController = TextEditingController(text: '');

  bool _isLoading = false;
  String _errorMessage = '';

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  bool validate() {
    if (nameController.text.isEmpty ||
        emailController.text.isEmpty ||
        passwordController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Semua field harus diisi';
      });
      return false;
    }
    if (passwordController.text.length < 8) {
      setState(() {
        _errorMessage = 'Password minimal 8 karakter';
      });
      return false;
    }
    return true;
  }

  void _register() async {
    if (!validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final navigator = Navigator.of(context);
    final scaffoldMessenger = ScaffoldMessenger.of(context);

    try {
      UserCredential userCredential = await FirebaseAuth.instance
          .createUserWithEmailAndPassword(
            email: emailController.text,
            password: passwordController.text,
          );

      if (userCredential.user != null) {
        await FirebaseFirestore.instance
            .collection('users')
            .doc(userCredential.user!.uid)
            .set({
              'username': nameController.text,
              'email': emailController.text,
              'createdAt': Timestamp.now(),
            });

        navigator.pushNamedAndRemoveUntil(LoginScreen.id, (route) => false);
        scaffoldMessenger.showSnackBar(
          const SnackBar(content: Text('Registrasi berhasil! Silakan login.')),
        );
      }
    } on FirebaseAuthException catch (e) {
      String message;
      if (e.code == 'email-already-in-use') {
        message = 'Email ini sudah terdaftar.';
      } else if (e.code == 'weak-password') {
        message = 'Password terlalu lemah.';
      } else {
        message = 'Terjadi kesalahan saat registrasi.';
      }
      setState(() {
        _errorMessage = message;
      });
    } catch (e) {
      // Menangkap error lain (misal dari Firestore)
      setState(() {
        _errorMessage = 'Gagal menyimpan data. Periksa koneksi internet Anda.';
      });
    } finally {
      // Jaminan untuk mematikan loading indicator
      setState(() {
        _isLoading = false;
      });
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
            'Register',
            style: blackTextStyle.copyWith(fontSize: 24, fontWeight: semiBold),
          ),
          Text(
            'Masukkan data anda',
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
                CustomFormField(title: 'Full Name', controller: nameController),
                const SizedBox(height: 16),
                CustomFormField(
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
                _isLoading
                    ? const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                    : CustomFilledButton(
                      title: 'Register',
                      onPressed: _register,
                    ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          CustomTextButton(
            title: 'Login',
            onPressed: () {
              Navigator.pushNamed(context, LoginScreen.id);
            },
          ),
        ],
      ),
    );
  }
}
