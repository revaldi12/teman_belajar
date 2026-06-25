import 'package:flutter/material.dart';
import 'api_service.dart';

class EditTugasPage extends StatefulWidget {
  final int userId;
  final dynamic tugas;
  const EditTugasPage({super.key, required this.userId, required this.tugas});

  @override
  State<EditTugasPage> createState() => _EditTugasPageState();
}

class _EditTugasPageState extends State<EditTugasPage> {
  late TextEditingController mataC;
  late TextEditingController judulC;
  late TextEditingController deadlineC;
  late TextEditingController kerangkaC;
  late String jenis;
  late String prioritas;
  late String status;

  @override
  void initState() {
    super.initState();
    mataC = TextEditingController(text: widget.tugas['mata_kuliah'].toString());
    judulC = TextEditingController(text: widget.tugas['judul_tugas'].toString());
    deadlineC = TextEditingController(text: widget.tugas['deadline'].toString());
    kerangkaC = TextEditingController(text: (widget.tugas['kerangka_tugas'] ?? '').toString());
    jenis = widget.tugas['jenis_tugas'].toString();
    prioritas = widget.tugas['prioritas'].toString();
    status = widget.tugas['status'].toString();
  }

  @override
  void dispose() {
    mataC.dispose();
    judulC.dispose();
    deadlineC.dispose();
    kerangkaC.dispose();
    super.dispose();
  }

  Future<void> update() async {
    final res = await ApiService.post('edit_tugas.php', {
      'id': widget.tugas['id'],
      'user_id': widget.userId,
      'mata_kuliah': mataC.text.trim(),
      'judul_tugas': judulC.text.trim(),
      'jenis_tugas': jenis,
      'deadline': deadlineC.text.trim(),
      'prioritas': prioritas,
      'status': status,
      'kerangka_tugas': kerangkaC.text.trim(),
    });
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'].toString())));
    if (res['success'] == true) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Tugas'), backgroundColor: Colors.white),
      body: Padding(
        padding: const EdgeInsets.all(24),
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
              TextField(controller: deadlineC, decoration: const InputDecoration(labelText: 'Deadline')),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(value: jenis, decoration: const InputDecoration(labelText: 'Jenis Tugas'), items: ['Makalah', 'Laporan', 'Artikel'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => jenis = v!)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(value: prioritas, decoration: const InputDecoration(labelText: 'Prioritas'), items: ['Rendah', 'Sedang', 'Tinggi'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => prioritas = v!)),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(value: status, decoration: const InputDecoration(labelText: 'Status'), items: ['Belum', 'Proses', 'Selesai'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => status = v!)),
              const SizedBox(height: 12),
              TextField(maxLines: 8, controller: kerangkaC, decoration: const InputDecoration(labelText: 'Kerangka Tugas')),
              const SizedBox(height: 16),
              ElevatedButton(onPressed: update, child: const Text('Simpan Perubahan')),
            ]),
          ),
        ),
      ),
    );
  }
}
