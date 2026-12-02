import 'package:material_ui/material_ui.dart';

import '../models/budget.dart';
import '../models/transaksi.dart';
import '../utils/format_rupiah.dart';
import '../widgets/app_header.dart';
import '../widgets/brutalist_card.dart';

// halaman budget
class BudgetScreen extends StatelessWidget {
  final List<Budget> daftarBudget;
  final ValueChanged<Budget> onEditAnggaran;
  final List<Transaksi> daftarTransaksi;

  const BudgetScreen({
    super.key,
    required this.daftarBudget,
    required this.onEditAnggaran,
    required this.daftarTransaksi,
  });

  @override
  Widget build(BuildContext context) {
    final sekarang = DateTime.now();
    final hariTerakhir = DateTime(sekarang.year, sekarang.month + 1, 0).day;
    final sisaHari = hariTerakhir - sekarang.day + 1;
    final pengeluaranPerKategori = <String, double>{};
    for (final transaksi in daftarTransaksi) {
      if (transaksi.tipe == 'Pengeluaran' &&
          transaksi.tanggal.year == sekarang.year &&
          transaksi.tanggal.month == sekarang.month) {
        pengeluaranPerKategori.update(
          transaksi.kategori,
          (total) => total + transaksi.nominal,
          ifAbsent: () => transaksi.nominal,
        );
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // header
        const AppHeader(
          title: 'Anggaran.',
          subtitle: 'Asisten Anggaran Bulanan',
        ),
        const SizedBox(height: 20),

        // daftar budget
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            itemCount: daftarBudget.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final budget = daftarBudget[index];
              final terpakai = pengeluaranPerKategori[budget.kategori] ?? 0.0;
              final rasio = (terpakai / budget.batas).clamp(0.0, 1.0);
              final sisa = double.parse(
                (budget.batas - terpakai).toStringAsFixed(2),
              );
              final (status, warnaStatus, saran) = switch (sisa) {
                < 0 => (
                  'Terlampaui',
                  const Color(0xFF9C2626),
                  'Lebih ${formatRupiah(-sisa)} dari batas.',
                ),
                0 => (
                  'Habis',
                  const Color(0xFF9C2626),
                  'Anggaran kategori ini sudah habis.',
                ),
                _ => (
                  rasio >= 0.8 ? 'Hampir Habis' : 'Aman',
                  rasio >= 0.8
                      ? const Color(0xFF825100)
                      : const Color(0xFF275D30),
                  'Sisa ${formatRupiah(sisa)}\n'
                      'Saran ${formatRupiah((sisa / sisaHari).floorToDouble())} '
                      'per hari selama $sisaHari hari.',
                ),
              };
              final warna = switch (budget.kategori) {
                'Transportasi' => const Color(0xFFFF9E9E),
                'Hiburan' => const Color(0xFFFFD166),
                _ => const Color(0xFFB5E48C),
              };

              return BrutalistCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // info teks
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            budget.kategori,
                            style: const TextStyle(
                              fontWeight: FontWeight.w900,
                              fontSize: 18,
                            ),
                          ),
                        ),
                        IconButton(
                          tooltip: 'Edit anggaran ${budget.kategori}',
                          onPressed: () => onEditAnggaran(budget),
                          icon: const Icon(Icons.edit_outlined),
                        ),
                      ],
                    ),
                    Text(
                      '${formatRupiah(terpakai)} / ${formatRupiah(budget.batas)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),

                    // progress bar custom
                    LayoutBuilder(
                      builder: (context, constraints) {
                        final double maxWidth = constraints.maxWidth;
                        return Stack(
                          children: [
                            // background bar
                            Container(
                              height: 24,
                              width: maxWidth,
                              decoration: BoxDecoration(
                                color: Colors.grey.shade200,
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: Colors.black,
                                  width: 2,
                                ),
                              ),
                            ),
                            // foreground bar
                            Positioned(
                              top: 0,
                              left: 0,
                              child: Container(
                                height: 24,
                                width: maxWidth * rasio,
                                decoration: BoxDecoration(
                                  color: warna,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: Colors.black,
                                    width: 2,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Text(
                      status,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        color: warnaStatus,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(saran),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
