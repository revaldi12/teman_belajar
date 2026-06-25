import 'package:flutter/material.dart';
import 'api_service.dart';
import 'ui_helper.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final namaC = TextEditingController();
  final emailC = TextEditingController();
  final passwordC = TextEditingController();
  bool loading = false;
  bool hidePassword = true;

  @override
  void dispose() {
    namaC.dispose();
    emailC.dispose();
    passwordC.dispose();
    super.dispose();
  }

  Future<void> register() async {
    if (namaC.text.trim().isEmpty || emailC.text.trim().isEmpty || passwordC.text.trim().isEmpty) {
      showMsg('Semua data wajib diisi');
      return;
    }
    setState(() => loading = true);
    try {
      final res = await ApiService.post('register.php', {
        'nama': namaC.text.trim(),
        'email': emailC.text.trim(),
        'password': passwordC.text.trim(),
      });
      if (!mounted) return;
      setState(() => loading = false);
      showMsg(res['message'].toString());
      if (res['success'] == true) Navigator.pop(context);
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
        imageOnRight: true,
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
                const Center(child: Text('Register', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w800, color: Color(0xFF1F2F55)))),
                const SizedBox(height: 20),
                const Text('Nama Lengkap', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                const SizedBox(height: 6),
                TextField(controller: namaC, decoration: const InputDecoration(hintText: 'Masukkan nama lengkap Anda', prefixIcon: Icon(Icons.person_outline, size: 18))),
                const SizedBox(height: 12),
                const Text('Email', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
                const SizedBox(height: 6),
                TextField(controller: emailC, keyboardType: TextInputType.emailAddress, decoration: const InputDecoration(hintText: 'Masukkan email Anda', prefixIcon: Icon(Icons.email_outlined, size: 18))),
                const SizedBox(height: 12),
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
                const SizedBox(height: 18),
                ElevatedButton(onPressed: loading ? null : register, child: Text(loading ? 'Memproses...' : 'Daftar')),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text('Sudah punya akun? ', style: TextStyle(fontSize: 12)),
                    InkWell(
                      onTap: () => Navigator.pop(context),
                      child: const Text('Login', style: TextStyle(color: blue, fontWeight: FontWeight.w700, fontSize: 12)),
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
