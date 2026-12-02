import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/transaksi.dart';
import '../utils/format_rupiah.dart';
import '../widgets/app_header.dart';
import '../widgets/brutalist_card.dart';

// halaman laporan
class LaporanScreen extends StatefulWidget {
  final List<Transaksi> daftarTransaksi;

  const LaporanScreen({super.key, required this.daftarTransaksi});

  @override
  State<LaporanScreen> createState() => _LaporanScreenState();
}

class _LaporanScreenState extends State<LaporanScreen> {
  static const _kanalLaporan = MethodChannel('dompetpintar/laporan');
  DateTime? _bulanDipilih;

  bool get _gunakanIntent =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  Future<void> _bagikanLaporan(String laporan) async {
    try {
      if (_gunakanIntent) {
        await _kanalLaporan.invokeMethod<void>('bagikan', laporan);
        return;
      }
      await Clipboard.setData(ClipboardData(text: laporan));
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Laporan disalin.')));
    } on PlatformException {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Laporan gagal dibagikan. Coba lagi.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final sekarang = DateTime.now();
    final bulanAwal = DateTime(sekarang.year, sekarang.month - 5);
    final bulan = List<DateTime>.generate(
      6,
      (index) => DateTime(bulanAwal.year, bulanAwal.month + index),
    );
    final pengeluaranBulanan = List<double>.filled(6, 0);

    for (final transaksi in widget.daftarTransaksi) {
      if (transaksi.tipe != 'Pengeluaran') {
        continue;
      }
      final index =
          (transaksi.tanggal.year - bulanAwal.year) * 12 +
          transaksi.tanggal.month -
          bulanAwal.month;
      if (index >= 0 && index < pengeluaranBulanan.length) {
        pengeluaranBulanan[index] += transaksi.nominal;
      }
    }

    final pengeluaranMaksimal = pengeluaranBulanan.fold<double>(
      0,
      (maximum, value) => value > maximum ? value : maximum,
    );
    final pilihanBulan = {
      ...bulan,
      for (final transaksi in widget.daftarTransaksi)
        DateTime(transaksi.tanggal.year, transaksi.tanggal.month),
    }.toList()..sort((a, b) => b.compareTo(a));
    final bulanLaporan = pilihanBulan.contains(_bulanDipilih)
        ? _bulanDipilih!
        : bulan.last;
    var pemasukan = 0.0;
    var pengeluaran = 0.0;
    var jumlahTransaksi = 0;
    for (final transaksi in widget.daftarTransaksi) {
      if (transaksi.tanggal.year != bulanLaporan.year ||
          transaksi.tanggal.month != bulanLaporan.month) {
        continue;
      }
      jumlahTransaksi++;
      if (transaksi.tipe == 'Pemasukan') {
        pemasukan += transaksi.nominal;
      } else {
        pengeluaran += transaksi.nominal;
      }
    }
    final ringkasan = [
      'Pemasukan ${formatRupiah(pemasukan)}',
      'Pengeluaran ${formatRupiah(pengeluaran)}',
      'Arus kas bersih ${formatRupiah(pemasukan - pengeluaran)}',
      '$jumlahTransaksi transaksi',
    ].join('\n');

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 56),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // header
          const AppHeader(title: 'Laporan.', subtitle: 'Analisis finansialmu.'),
          const SizedBox(height: 32),

          // card grafik
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: BrutalistCard(
              height: 300,
              child: Column(
                children: [
                  const Text(
                    "Pengeluaran 6 Bulan Terakhir",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),

                  const Spacer(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: List<Widget>.generate(bulan.length, (index) {
                      return Column(
                        mainAxisAlignment: MainAxisAlignment.end,
                        children: [
                          // batang grafik
                          Container(
                            width: 32,
                            height: pengeluaranMaksimal == 0
                                ? 0
                                : 180 *
                                      (pengeluaranBulanan[index] /
                                          pengeluaranMaksimal),
                            decoration: BoxDecoration(
                              color: const Color(0xFFB5E48C),
                              border: Border.all(color: Colors.black, width: 2),
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(4),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          // label bulan
                          Text(
                            _namaBulan(bulan[index].month).substring(0, 3),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: BrutalistCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Ringkasan Bulanan',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  DropdownButton<DateTime>(
                    isExpanded: true,
                    value: bulanLaporan,
                    items: [
                      for (final periode in pilihanBulan)
                        DropdownMenuItem(
                          value: periode,
                          child: Text(_namaPeriode(periode)),
                        ),
                    ],
                    onChanged: (periode) =>
                        setState(() => _bulanDipilih = periode),
                  ),
                  const SizedBox(height: 8),
                  Text(ringkasan),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: () => _bagikanLaporan(
                      'Laporan DompetPintar - ${_namaPeriode(bulanLaporan)}\n\n$ringkasan',
                    ),
                    icon: Icon(_gunakanIntent ? Icons.share : Icons.copy),
                    label: Text(
                      _gunakanIntent ? 'Bagikan laporan' : 'Salin laporan',
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _namaPeriode(DateTime periode) =>
      '${_namaBulan(periode.month)} ${periode.year}';

  String _namaBulan(int month) {
    const namaBulan = [
      'Januari',
      'Februari',
      'Maret',
      'April',
      'Mei',
      'Juni',
      'Juli',
      'Agustus',
      'September',
      'Oktober',
      'November',
      'Desember',
    ];
    return namaBulan[month - 1];
  }
}
