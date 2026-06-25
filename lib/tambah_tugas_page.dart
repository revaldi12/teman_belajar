import 'package:flutter/material.dart';
import 'api_service.dart';
import 'ui_helper.dart';

class TambahTugasPage extends StatefulWidget {
  final int userId;
  const TambahTugasPage({super.key, required this.userId});

  @override
  State<TambahTugasPage> createState() => _TambahTugasPageState();
}

class _TambahTugasPageState extends State<TambahTugasPage> {
  final mataC = TextEditingController();
  final judulC = TextEditingController();
  final deadlineC = TextEditingController();
  String jenis = 'Makalah';
  String prioritas = 'Sedang';
  String status = 'Proses';
  String kerangka = '';

  @override
  void dispose() {
    mataC.dispose();
    judulC.dispose();
    deadlineC.dispose();
    super.dispose();
  }

  Future<void> generateKerangka() async {
    if (judulC.text.trim().isEmpty) {
      showMsg('Judul tugas wajib diisi sebelum generate');
      return;
    }
    final res = await ApiService.post('generate_kerangka.php', {
      'judul_tugas': judulC.text.trim(),
      'jenis_tugas': jenis,
    });
    if (res['success'] == true) {
      setState(() => kerangka = res['kerangka'].toString());
    } else {
      showMsg(res['message'].toString());
    }
  }

  Future<void> simpan() async {
    if (mataC.text.trim().isEmpty || judulC.text.trim().isEmpty || deadlineC.text.trim().isEmpty) {
      showMsg('Mata kuliah, judul tugas, dan deadline wajib diisi');
      return;
    }
    final res = await ApiService.post('tambah_tugas.php', {
      'user_id': widget.userId,
      'mata_kuliah': mataC.text.trim(),
      'judul_tugas': judulC.text.trim(),
      'jenis_tugas': jenis,
      'deadline': deadlineC.text.trim(),
      'prioritas': prioritas,
      'status': status,
      'kerangka_tugas': kerangka,
    });
    if (!mounted) return;
    showMsg(res['message'].toString());
    if (res['success'] == true) Navigator.pop(context);
  }

  void showMsg(String msg) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Tambah Tugas'), backgroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(24),
        child: Row(children: [
          Expanded(
            child: Card(
              elevation: 0,
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: ListView(children: [
                  TextField(controller: mataC, decoration: const InputDecoration(labelText: 'Mata Kuliah')),
                  const SizedBox(height: 12),
                  TextField(controller: judulC, decoration: const InputDecoration(labelText: 'Judul Tugas')),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(value: jenis, decoration: const InputDecoration(labelText: 'Jenis Tugas'), items: ['Makalah', 'Laporan', 'Artikel'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => jenis = v!)),
                  const SizedBox(height: 12),
                  TextField(controller: deadlineC, decoration: const InputDecoration(labelText: 'Deadline contoh 2026-06-30')),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(value: prioritas, decoration: const InputDecoration(labelText: 'Prioritas'), items: ['Rendah', 'Sedang', 'Tinggi'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => prioritas = v!)),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(value: status, decoration: const InputDecoration(labelText: 'Status'), items: ['Belum', 'Proses', 'Selesai'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => status = v!)),
                  const SizedBox(height: 16),
                  ElevatedButton(onPressed: generateKerangka, child: const Text('Generate Kerangka')),
                  const SizedBox(height: 10),
                  ElevatedButton(onPressed: simpan, child: const Text('Simpan Tugas')),
                ]),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(color: softBlue, borderRadius: BorderRadius.circular(14)),
              child: SingleChildScrollView(child: Text(kerangka.isEmpty ? 'Hasil kerangka akan tampil di sini.' : kerangka, style: const TextStyle(height: 1.7))),
            ),
          ),
        ]),
      ),
    );
  }
}
