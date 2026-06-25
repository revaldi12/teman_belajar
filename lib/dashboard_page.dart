import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'api_service.dart';
import 'edit_tugas_page.dart';
import 'tambah_tugas_page.dart';
import 'ui_helper.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  int userId = 0;
  String nama = 'Revaldi';
  List<dynamic> tugas = [];
  bool loading = true;
  int menu = 0;

  final genMataC = TextEditingController(text: 'Pilih mata kuliah');
  final genJudulC = TextEditingController();
  String genJenis = 'Makalah';
  final genDeadlineC = TextEditingController();
  String hasilKerangka = '';

  @override
  void initState() {
    super.initState();
    loadUser();
  }

  @override
  void dispose() {
    genMataC.dispose();
    genJudulC.dispose();
    genDeadlineC.dispose();
    super.dispose();
  }

  Future<void> loadUser() async {
    final prefs = await SharedPreferences.getInstance();
    userId = prefs.getInt('user_id') ?? 0;
    nama = prefs.getString('nama') ?? 'Revaldi';
    if (userId == 0) {
      if (!mounted) return;
      Navigator.pushReplacementNamed(context, '/login');
      return;
    }
    await getTugas();
  }

  Future<void> getTugas() async {
    setState(() => loading = true);
    try {
      final res = await ApiService.get('get_tugas.php?user_id=$userId');
      if (res['success'] == true) tugas = res['data'] as List<dynamic>;
    } catch (_) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Gagal mengambil data tugas')));
    }
    if (mounted) setState(() => loading = false);
  }

  Future<void> hapusTugas(dynamic item) async {
    final res = await ApiService.post('hapus_tugas.php', {'id': item['id'], 'user_id': userId});
    if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'].toString())));
    await getTugas();
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, '/login');
  }

  Future<void> generateKerangka() async {
    if (genJudulC.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Judul tugas wajib diisi')));
      return;
    }
    final res = await ApiService.post('generate_kerangka.php', {
      'judul_tugas': genJudulC.text.trim(),
      'jenis_tugas': genJenis,
    });
    if (!mounted) return;
    if (res['success'] == true) {
      setState(() => hasilKerangka = res['kerangka'].toString());
    } else {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(res['message'].toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F9FF),
      body: Row(
        children: [
          _sidebar(),
          Expanded(
            child: Column(
              children: [
                _topbar(),
                Expanded(
                  child: loading
                      ? const Center(child: CircularProgressIndicator())
                      : Padding(
                          padding: const EdgeInsets.all(24),
                          child: menu == 2 ? _generatePage() : _dashboardPage(),
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _topbar() {
    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 24),
      decoration: const BoxDecoration(color: Colors.white, boxShadow: [BoxShadow(color: Color(0x0F000000), blurRadius: 10)]),
      child: Row(
        children: [
          const Spacer(),
          const Icon(Icons.notifications_none, color: Color(0xFF59657A)),
          const SizedBox(width: 18),
          const CircleAvatar(radius: 15, backgroundColor: Color(0xFFEAF4FF), child: Icon(Icons.person, color: blue, size: 18)),
          const SizedBox(width: 8),
          Text(nama, style: const TextStyle(fontWeight: FontWeight.w700)),
          const Icon(Icons.keyboard_arrow_down),
        ],
      ),
    );
  }

  Widget _sidebar() {
    return Container(
      width: 220,
      color: blue,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(padding: EdgeInsets.all(18), child: TopLogo()),
          _menuItem(0, Icons.dashboard_outlined, 'Dashboard'),
          _menuItem(1, Icons.assignment_outlined, 'Tugas'),
          _menuItem(2, Icons.auto_fix_high_outlined, 'Generate Kerangka'),
          _menuItem(3, Icons.calendar_month_outlined, 'Mata Kuliah'),
          _menuItem(4, Icons.person_outline, 'Profil'),
          const Spacer(),
          Padding(padding: const EdgeInsets.only(bottom: 20), child: _menuLogout()),
        ],
      ),
    );
  }

  Widget _menuItem(int index, IconData icon, String title) {
    final active = menu == index;
    return InkWell(
      onTap: () => setState(() => menu = index),
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(color: active ? darkBlue : Colors.transparent, borderRadius: BorderRadius.circular(8)),
        child: Row(children: [Icon(icon, color: Colors.white, size: 20), const SizedBox(width: 10), Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 13))]),
      ),
    );
  }

  Widget _menuLogout() {
    return InkWell(
      onTap: logout,
      child: const Padding(
        padding: EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Row(children: [Icon(Icons.logout, color: Colors.white, size: 20), SizedBox(width: 10), Text('Logout', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600))]),
      ),
    );
  }

  Widget _dashboardPage() {
    final total = tugas.length;
    final belum = tugas.where((e) => e['status'].toString() != 'Selesai').length;
    final selesai = tugas.where((e) => e['status'].toString() == 'Selesai').length;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(children: [
          Expanded(child: _statCard('Total Tugas', total.toString(), Icons.assignment, blue)),
          const SizedBox(width: 16),
          Expanded(child: _statCard('Belum Selesai', belum.toString(), Icons.pending_actions, Colors.orange)),
          const SizedBox(width: 16),
          Expanded(child: _statCard('Selesai', selesai.toString(), Icons.check_circle, Colors.green)),
        ]),
        const SizedBox(height: 24),
        Expanded(child: _taskTable()),
      ],
    );
  }

  Widget _statCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 15)]),
      child: Row(children: [
        Container(width: 52, height: 52, decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(12)), child: Icon(icon, color: color, size: 28)),
        const SizedBox(width: 16),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(color: Color(0xFF607089), fontWeight: FontWeight.w600)), const SizedBox(height: 4), Text(value, style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800))]),
      ]),
    );
  }

  Widget _taskTable() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 15)]),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          const Text('Daftar Tugas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
          const Spacer(),
          SizedBox(width: 150, child: ElevatedButton.icon(onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => TambahTugasPage(userId: userId))); await getTugas(); }, icon: const Icon(Icons.add, size: 18), label: const Text('Tambah'))),
        ]),
        const SizedBox(height: 12),
        Container(
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 14),
          decoration: BoxDecoration(color: const Color(0xFFF3F7FC), borderRadius: BorderRadius.circular(8)),
          child: const Row(children: [Expanded(flex: 2, child: Text('Mata Kuliah', style: TextStyle(fontWeight: FontWeight.w800))), Expanded(flex: 3, child: Text('Judul Tugas', style: TextStyle(fontWeight: FontWeight.w800))), Expanded(child: Text('Deadline', style: TextStyle(fontWeight: FontWeight.w800))), Expanded(child: Text('Status', style: TextStyle(fontWeight: FontWeight.w800))), Expanded(child: Text('Prioritas', style: TextStyle(fontWeight: FontWeight.w800))), SizedBox(width: 90, child: Text('Aksi', style: TextStyle(fontWeight: FontWeight.w800)))]),
        ),
        Expanded(
          child: tugas.isEmpty
              ? const Center(child: Text('Belum ada tugas'))
              : ListView.separated(
                  itemCount: tugas.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, i) {
                    final item = tugas[i];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                      child: Row(children: [
                        Expanded(flex: 2, child: Text(item['mata_kuliah'].toString())),
                        Expanded(flex: 3, child: Text(item['judul_tugas'].toString(), style: const TextStyle(fontWeight: FontWeight.w600))),
                        Expanded(child: Text(item['deadline'].toString())),
                        Expanded(child: _pill(item['status'].toString())),
                        Expanded(child: _pill(item['prioritas'].toString())),
                        SizedBox(width: 90, child: Row(children: [IconButton(icon: const Icon(Icons.edit, color: Colors.green, size: 20), onPressed: () async { await Navigator.push(context, MaterialPageRoute(builder: (_) => EditTugasPage(userId: userId, tugas: item))); await getTugas(); }), IconButton(icon: const Icon(Icons.delete, color: Colors.red, size: 20), onPressed: () => hapusTugas(item))])),
                      ]),
                    );
                  },
                ),
        ),
        Center(child: TextButton(onPressed: getTugas, child: const Text('Lihat semua tugas'))),
      ]),
    );
  }

  Widget _pill(String text) {
    final isHigh = text == 'Tinggi';
    final isLow = text == 'Rendah';
    final isDone = text == 'Selesai';
    final color = isHigh ? Colors.red : isLow || isDone ? Colors.green : text == 'Proses' ? Colors.orange : blue;
    return Align(alignment: Alignment.centerLeft, child: Container(padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5), decoration: BoxDecoration(color: color.withOpacity(.12), borderRadius: BorderRadius.circular(20)), child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 12))));
  }

  Widget _generatePage() {
    return Row(children: [
      SizedBox(
        width: 420,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(14), boxShadow: const [BoxShadow(color: Color(0x0F000000), blurRadius: 15)]),
          child: ListView(children: [
            const Text('Generate Kerangka Tugas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
            const SizedBox(height: 18),
            const Text('Mata Kuliah', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
            const SizedBox(height: 6),
            TextField(controller: genMataC, decoration: const InputDecoration(prefixIcon: Icon(Icons.menu_book_outlined, size: 18))),
            const SizedBox(height: 12),
            const Text('Judul Tugas', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
            const SizedBox(height: 6),
            TextField(controller: genJudulC, decoration: const InputDecoration(hintText: 'Masukkan judul tugas')),
            const SizedBox(height: 12),
            const Text('Jenis Tugas', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
            const SizedBox(height: 6),
            DropdownButtonFormField<String>(value: genJenis, decoration: const InputDecoration(), items: ['Makalah', 'Laporan', 'Artikel'].map((e) => DropdownMenuItem(value: e, child: Text(e))).toList(), onChanged: (v) => setState(() => genJenis = v!)),
            const SizedBox(height: 12),
            const Text('Deadline', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 12)),
            const SizedBox(height: 6),
            TextField(controller: genDeadlineC, decoration: const InputDecoration(hintText: 'Pilih tanggal deadline', prefixIcon: Icon(Icons.calendar_month_outlined, size: 18))),
            const SizedBox(height: 18),
            ElevatedButton(onPressed: generateKerangka, child: const Text('Generate')),
          ]),
        ),
      ),
      const SizedBox(width: 24),
      Expanded(
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(color: const Color(0xFFEAF4FF), borderRadius: BorderRadius.circular(14), border: Border.all(color: const Color(0xFFD4E8FF))),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Row(children: [Icon(Icons.description_outlined, color: blue), SizedBox(width: 10), Text('Hasil Kerangka', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: blue))]),
            const SizedBox(height: 16),
            Expanded(child: SingleChildScrollView(child: Text(hasilKerangka.isEmpty ? 'BAB I Pendahuluan\n1.1 Latar Belakang\n1.2 Rumusan Masalah\n1.3 Tujuan\n\nBAB II Pembahasan\n\nBAB III Penutup' : hasilKerangka, style: const TextStyle(height: 1.8, fontWeight: FontWeight.w600)))),
          ]),
        ),
      ),
    ]);
  }
}
