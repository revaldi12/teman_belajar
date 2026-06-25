import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import 'ui_helper.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  bool loading = false;
  bool hidePassword = true;

  @override
  void dispose() {
    emailC.dispose();
    passwordC.dispose();
    super.dispose();
  }

  Future<void> login() async {
    if (emailC.text.trim().isEmpty || passwordC.text.trim().isEmpty) {
      showMsg('Email dan password wajib diisi');
      return;
    }
    setState(() => loading = true);
    try {
      final res = await ApiService.post('login.php', {
        'email': emailC.text.trim(),
        'password': passwordC.text.trim(),
      });
      if (!mounted) return;
      setState(() => loading = false);
      if (res['success'] == true) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setInt('user_id', int.parse(res['user']['id'].toString()));
        await prefs.setString('nama', res['user']['nama'].toString());
        if (!mounted) return;
        Navigator.pushReplacementNamed(context, '/dashboard');
      } else {
        showMsg(res['message'].toString());
      }
    } catch (_) {
      if (!mounted) return;
      setState(() => loading = false);
      showMsg('Gagal terhubung ke server. Periksa XAMPP dan baseUrl.');
    }
  }

  void showMsg(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: WaveBackground(
        child: Center(
          child: Container(
            width: 360,
            padding: const EdgeInsets.all(26),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 24, offset: Offset(0, 10))],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Center(
                  child: Text('Login', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1F2F55))),
                ),
                const SizedBox(height: 22),
                const Text('Email', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                const SizedBox(height: 6),
                TextField(
                  controller: emailC,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(hintText: 'Masukkan email Anda', prefixIcon: Icon(Icons.email_outlined, size: 18)),
                ),
                const SizedBox(height: 15),
                const Text('Password', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                const SizedBox(height: 6),
                TextField(
                  controller: passwordC,
                  obscureText: hidePassword,
                  decoration: InputDecoration(
                    hintText: 'Masukkan password Anda',
                    prefixIcon: const Icon(Icons.lock_outline, size: 18),
                    suffixIcon: IconButton(
                      icon: Icon(hidePassword ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
                      onPressed: () => setState(() => hidePassword = !hidePassword),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ElevatedButton(onPressed: loading ? null : login, child: Text(loading ? 'Memproses...' : 'Masuk')),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Belum punya akun? ', style: TextStyle(fontSize: 12)),
                    InkWell(
                      onTap: () => Navigator.pushNamed(context, '/register'),
                      child: const Text('Daftar', style: TextStyle(color: blue, fontWeight: FontWeight.w700, fontSize: 12)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
