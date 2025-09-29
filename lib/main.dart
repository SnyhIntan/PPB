import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sistem Monitoring Nilai - Enhanced',
      theme: ThemeData(
        colorScheme: const ColorScheme.light(
          primary: Colors.black,
          onPrimary: Colors.white,
        ),
        useMaterial3: true,
      ),
      home: const SistemMonitoringPage(),
      debugShowCheckedModeBanner: false,
    );
  }
}

// ======================= MODEL =========================

class Nilai {
  final String mataPelajaran;
  final double skor;

  const Nilai({required this.mataPelajaran, required this.skor});
}

class Siswa {
  final String id;
  final String nama;
  final String? pembimbingAkademik;
  final List<Nilai> _daftarNilai = [];

  Siswa({required this.id, required this.nama, this.pembimbingAkademik});

  bool tambahNilai(Nilai nilai) {
    final index = _daftarNilai.indexWhere(
      (n) => n.mataPelajaran.toLowerCase() == nilai.mataPelajaran.toLowerCase(),
    );
    if (index != -1) {
      _daftarNilai[index] = nilai;
      return false;
    } else {
      _daftarNilai.add(nilai);
      return true;
    }
  }

  List<Nilai> get daftarNilai => List.unmodifiable(_daftarNilai);

  double get rataRata {
    if (_daftarNilai.isEmpty) return 0.0;
    final total = _daftarNilai.fold<double>(0.0, (sum, n) => sum + n.skor);
    return total / _daftarNilai.length;
  }

  String get predikat {
    final rata = rataRata;
    if (rata >= 90) return 'A (Sangat Baik)';
    if (rata >= 80) return 'B (Baik)';
    if (rata >= 70) return 'C (Cukup)';
    if (rata >= 60) return 'D (Kurang)';
    return 'E (Sangat Kurang)';
  }

  String get statusKelulusan => rataRata >= 75 ? 'LULUS' : 'TIDAK LULUS';
}

class SistemMonitoring {
  final Map<String, Siswa> _daftarSiswa = {};

  void tambahSiswa(Siswa siswa) {
    _daftarSiswa[siswa.id] = siswa;
  }

  Siswa? cariSiswa(String id) => _daftarSiswa[id];

  List<Siswa> get semuaSiswa => _daftarSiswa.values.toList()
    ..sort((a, b) => a.id.compareTo(b.id));
}

// ======================= PAGE =========================

class SistemMonitoringPage extends StatefulWidget {
  const SistemMonitoringPage({super.key});

  @override
  State<SistemMonitoringPage> createState() => _SistemMonitoringPageState();
}

class _SistemMonitoringPageState extends State<SistemMonitoringPage> {
  final SistemMonitoring sistem = SistemMonitoring();
  int _selectedIndex = 0;

  // Tambah Siswa
  final TextEditingController _id = TextEditingController();
  final TextEditingController _namaSiswa = TextEditingController();
  final TextEditingController _pembimbing = TextEditingController();

  // Input Nilai
  final TextEditingController _idNilai = TextEditingController();
  final TextEditingController _mapel = TextEditingController();
  final TextEditingController _skor = TextEditingController();

  // Cari Siswa
  final TextEditingController _cariId = TextEditingController();
  Siswa? _hasilPencarian;


  @override
  void dispose() {
    _id.dispose();
    _namaSiswa.dispose();
    _pembimbing.dispose();
    _idNilai.dispose();
    _mapel.dispose();
    _skor.dispose();
    _cariId.dispose();
    super.dispose();
  }

  void _showSnack(BuildContext context, String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.black)),
        backgroundColor: error ? Colors.grey.shade400 : Colors.grey.shade200,
      ),
    );
  }

  void _tambahSiswa() {
    final id = _id.text.trim();
    final nama = _namaSiswa.text.trim();
    String? pembimbing = _pembimbing.text.trim();
    if (pembimbing.isEmpty) pembimbing = null;

    if (id.isEmpty || nama.isEmpty) {
      _showSnack(context, 'ID dan Nama tidak boleh kosong', error: true);
      return;
    }
    if (sistem.cariSiswa(id) != null) {
      _showSnack(context, 'Siswa dengan ID $id sudah ada', error: true);
      return;
    }

    sistem.tambahSiswa(Siswa(id: id, nama: nama, pembimbingAkademik: pembimbing));
    _id.clear();
    _namaSiswa.clear();
    _pembimbing.clear();
    setState(() {});
    _showSnack(context, 'Siswa ID $id berhasil ditambahkan');
  }

  void _inputNilai() {
    final id = _idNilai.text.trim();
    final mapel = _mapel.text.trim();
    final skorInput = _skor.text.trim().replaceAll(',', '.');

    if (id.isEmpty || mapel.isEmpty || skorInput.isEmpty) {
      _showSnack(context, 'Semua field wajib diisi', error: true);
      return;
    }

    final skor = double.tryParse(skorInput);
    if (skor == null || skor < 0 || skor > 100) {
      _showSnack(context, 'Skor harus angka 0-100', error: true);
      return;
    }

    final siswa = sistem.cariSiswa(id);
    if (siswa == null) {
      _showSnack(context, 'Siswa dengan ID $id tidak ditemukan', error: true);
      return;
    }

    final isNew = siswa.tambahNilai(Nilai(mataPelajaran: mapel, skor: skor));
    if (isNew) {
      _showSnack(context, 'Nilai "$mapel" untuk siswa ID ${siswa.id} berhasil ditambahkan');
    } else {
      _showSnack(context, 'Nilai "$mapel" untuk siswa ID ${siswa.id} berhasil diperbarui');
    }

    _idNilai.clear();
    _mapel.clear();
    _skor.clear();
    setState(() {});
  }

  void _cariSiswa() {
    final id = _cariId.text.trim();
    if (id.isEmpty) {
      setState(() {
        _hasilPencarian = null;
      });
      _showSnack(context, 'Masukkan ID untuk pencarian', error: true);
      return;
    }
    setState(() {
      _hasilPencarian = sistem.cariSiswa(id);
    });
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // ======================= WIDGET =========================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sistem Monitoring Nilai'),
        centerTitle: true,
        backgroundColor: Colors.white,
        foregroundColor: Colors.black,
        elevation: 1,
      ),
      body: _buildCurrentScreen(),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard),
            label: 'Dashboard',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.grid_view),
            label: 'Grid View',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.manage_search),
            label: 'Kelola',
          ),
        ],
      ),
    );
  }

  Widget _buildCurrentScreen() {
    switch (_selectedIndex) {
      case 0:
        return _buildDashboardScreen();
      case 1:
        return _buildGridViewScreen();
      case 2:
        return _buildManagementScreen();
      default:
        return _buildDashboardScreen();
    }
  }

  // ======================= DASHBOARD =========================

  Widget _buildDashboardScreen() {
    final semuaSiswa = sistem.semuaSiswa;
    final totalSiswa = semuaSiswa.length;
    final siswaLulus = semuaSiswa.where((s) => s.statusKelulusan == 'LULUS').length;
    final rataRataKelas = semuaSiswa.isEmpty ? 0.0 : 
        semuaSiswa.map((s) => s.rataRata).reduce((a, b) => a + b) / totalSiswa;

    return Stack(
      children: [
        Container(
          decoration: BoxDecoration(
            color: Colors.grey.shade50,
          ),
        ),
        
        SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.black54),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.school, size: 20, color: Colors.black),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Monitoring Nilai',
                                style: TextStyle(
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Kelola nilai siswa dengan mudah',
                                style: TextStyle(color: Colors.black54, fontSize: 12),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                ],
              ),

              const SizedBox(height: 16), 

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 2,
                mainAxisSpacing: 2,
                childAspectRatio: 6.5,
                children: [
                  _Statistik(
                    title: 'Total Siswa',
                    value: totalSiswa.toString(),
                    icon: Icons.people,
                    color: Colors.black,
                  ),
                  _Statistik(
                    title: 'Siswa Lulus',
                    value: '$siswaLulus/$totalSiswa',
                    icon: Icons.celebration,
                    color: Colors.black,
                  ),
                  _Statistik(
                    title: 'Rata-rata',
                    value: rataRataKelas.toStringAsFixed(1),
                    icon: Icons.bar_chart,
                    color: Colors.black,
                  ),
                  _Statistik(
                    title: 'Status',
                    value: 'Aktif',
                    icon: Icons.check_circle,
                    color: Colors.black,
                  ),
                ],
              ),

              const SizedBox(height: 16),

              const Text(
                'Aksi Cepat',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 8),

              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisSpacing: 2, 
                mainAxisSpacing: 2, 
                childAspectRatio: 7,
                children: [
                  _AksiCepat(
                    title: 'Tambah Siswa',
                    icon: Icons.person_add,
                    onTap: () => _onItemTapped(2),
                  ),
                  _AksiCepat(
                    title: 'Input Nilai',
                    icon: Icons.edit_note,
                    onTap: () => _onItemTapped(2),
                  ),
                  _AksiCepat(
                    title: 'Cari Siswa',
                    icon: Icons.search,
                    onTap: () => _onItemTapped(2),
                  ),
                  _AksiCepat(
                    title: 'Laporan',
                    icon: Icons.assignment,
                    onTap: () => _popupLaporan(context),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }

  // ======================= GRID VIEW =========================

  Widget _buildGridViewScreen() {
    final semuaSiswa = sistem.semuaSiswa;

    return Container(
      color: Colors.grey.shade50,
      child: semuaSiswa.isEmpty
          ? const Center(
              child: Text(
                'Tidak ada data siswa',
                style: TextStyle(color: Colors.black54),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                crossAxisSpacing: 2,
                mainAxisSpacing: 2,
                childAspectRatio: 2,
              ),
              itemCount: semuaSiswa.length,
              itemBuilder: (context, index) => _CardSiswa(siswa: semuaSiswa[index]),
            ),
    );
  }

  // ======================= MANAGEMENT SCREEN =========================

  Widget _buildManagementScreen() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _tambahSiswaCard(),
          const SizedBox(height: 16),
          _inputNilaiCard(),
          const SizedBox(height: 16),
          _cariSiswaCard(),
          const SizedBox(height: 16),
          _daftarCard(),
        ],
      ),
    );
  }

  // ======================= WIDGET KOMPONEN =========================

  Widget _card({required IconData icon, required String title, required Widget child}) {
    return Card(
      color: Colors.white,
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.black54),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: Colors.black),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }

  Widget _tambahSiswaCard() {
    return _card(
      icon: Icons.person_add,
      title: "Tambah Siswa",
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _id,
                  decoration: const InputDecoration(
                    labelText: 'ID Siswa',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _tambahSiswa(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _namaSiswa,
                  decoration: const InputDecoration(
                    labelText: 'Nama',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _tambahSiswa(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _pembimbing,
            decoration: const InputDecoration(
              labelText: 'Pembimbing Akademik (opsional)',
              border: OutlineInputBorder(),
            ),
            onSubmitted: (_) => _tambahSiswa(),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _tambahSiswa,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.grey.shade200,
                foregroundColor: Colors.black,
              ),
              child: const Text('Tambah'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _inputNilaiCard() {
    return _card(
      icon: Icons.edit_note,
      title: "Input Nilai",
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _idNilai,
                  decoration: const InputDecoration(
                    labelText: 'ID Siswa',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _inputNilai(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _mapel,
                  decoration: const InputDecoration(
                    labelText: 'Mata Pelajaran',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _inputNilai(),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _skor,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Skor (0-100)',
                    border: OutlineInputBorder(),
                  ),
                  onSubmitted: (_) => _inputNilai(),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _inputNilai,
              style: FilledButton.styleFrom(
                backgroundColor: Colors.grey.shade200,
                foregroundColor: Colors.black,
              ),
              child: const Text('Simpan Nilai'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cariSiswaCard() {
    final siswa = _hasilPencarian;

    return _card(
      icon: Icons.search,
      title: "Cari Siswa",
      child: Column(
        children: [
          TextField(
            controller: _cariId,
            onChanged: (value) => _cariSiswa(),
            decoration: InputDecoration(
              labelText: 'Masukkan ID Siswa',
              border: const OutlineInputBorder(),
              suffixIcon: _cariId.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear),
                      onPressed: () {
                        setState(() {
                          _cariId.clear();
                          _hasilPencarian = null;
                        });
                      },
                    )
                  : null,
            ),
          ),
          const SizedBox(height: 12),
          if (_cariId.text.isEmpty)
            const Text('Ketik ID siswa untuk mencari', style: TextStyle(color: Colors.black54))
          else if (siswa == null)
            const Text('Siswa tidak ditemukan', style: TextStyle(color: Colors.black))
          else
            _DetailSiswa(siswa: siswa),
        ],
      ),
    );
  }

  Widget _daftarCard() {
    final semua = sistem.semuaSiswa;
    return _card(
      icon: Icons.list_alt,
      title: "Laporan Lengkap",
      child: semua.isEmpty
          ? const Text('Tidak ada data siswa', style: TextStyle(color: Colors.black54))
          : ListView.separated(
              physics: const NeverScrollableScrollPhysics(),
              shrinkWrap: true,
              itemCount: semua.length,
              separatorBuilder: (_, __) => const Divider(height: 24, color: Colors.black26),
              itemBuilder: (context, index) => _DetailSiswa(siswa: semua[index]),
            ),
    );
  }

  void _popupLaporan(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Laporan Sistem'),
        content: const Text('Fitur laporan lengkap akan segera tersedia'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }
}

// ======================= CUSTOM WIDGETS =========================

class _Statistik extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _Statistik({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.black54),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 28, color: color),
            const SizedBox(height: 6), 
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(
                color: Colors.black54,
                fontSize: 12,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _AksiCepat extends StatelessWidget {
  final String title;
  final IconData icon;
  final VoidCallback onTap;

  const _AksiCepat({
    required this.title,
    required this.icon,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.black54),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 24, color: Colors.black), 
              const SizedBox(height: 6),
              Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                  color: Colors.black,
                  fontSize: 12,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ======================= CARD SISWA DI GRID VIEW =========================

class _CardSiswa extends StatelessWidget {
  final Siswa siswa;

  const _CardSiswa({required this.siswa});

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: Colors.black54),
      ),
      child: Container(
        padding: const EdgeInsets.all(12),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.black54),
              ),
              child: Center(
                child: Text(
                  siswa.nama.substring(0, 1).toUpperCase(),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Colors.black,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              siswa.nama,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Colors.black,
              ),
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 4),
            Text(
              'ID: ${siswa.id}',
              style: const TextStyle(
                fontSize: 11,
                color: Colors.black54,
              ),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: siswa.statusKelulusan == 'LULUS' 
                    ? Colors.green.shade100 
                    : Colors.red.shade100,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: siswa.statusKelulusan == 'LULUS' 
                      ? Colors.green 
                      : Colors.red,
                ),
              ),
              child: Text(
                siswa.statusKelulusan,
                style: TextStyle(
                  color: siswa.statusKelulusan == 'LULUS' 
                      ? Colors.green 
                      : Colors.red,
                  fontWeight: FontWeight.bold,
                  fontSize: 10,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ======================= DETAIL SISWA =========================

class _DetailSiswa extends StatelessWidget {
  final Siswa siswa;
  const _DetailSiswa({required this.siswa});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      margin: const EdgeInsets.only(top: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.black54),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('ID : ${siswa.id}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
          const SizedBox(height: 4),
          Text('Nama : ${siswa.nama}', style: const TextStyle(fontWeight: FontWeight.w500, color: Colors.black)),
          const SizedBox(height: 4),
          Text('Pembimbing Akademik : ${siswa.pembimbingAkademik ?? 'Tidak ada'}', style: const TextStyle(color: Colors.black)),
          const SizedBox(height: 12),
          const Text('Daftar Nilai :', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
          const SizedBox(height: 6),
          if (siswa.daftarNilai.isEmpty)
            const Text('Belum ada nilai', style: TextStyle(color: Colors.black54)),
          if (siswa.daftarNilai.isNotEmpty)
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: siswa.daftarNilai
                  .map(
                    (n) => Chip(
                      label: Text('${n.mataPelajaran} : ${n.skor.toStringAsFixed(1)}', style: const TextStyle(color: Colors.black)),
                      backgroundColor: Colors.grey.shade200,
                      side: const BorderSide(color: Colors.black54),
                    ),
                  )
                  .toList(),
            ),
          const SizedBox(height: 12),
          Text('Rata-rata : ${siswa.rataRata.toStringAsFixed(2)}', style: const TextStyle(color: Colors.black)),
          Text('Predikat  : ${siswa.predikat}', style: const TextStyle(color: Colors.black)),
          const SizedBox(height: 4),
          Text('Status     : ${siswa.statusKelulusan}', style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.black)),
        ],
      ),
    );
  }
}