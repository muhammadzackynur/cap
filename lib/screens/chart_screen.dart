// lib/screens/chart_screen.dart

import 'package:flutter/material.dart';
import 'package:csv/csv.dart';
import 'package:http/http.dart' as http;
import '../widgets/rab_bar_chart.dart';

class ChartScreen extends StatefulWidget {
  const ChartScreen({super.key});

  @override
  State<ChartScreen> createState() => _ChartScreenState();
}

class _ChartScreenState extends State<ChartScreen> {
  List<List<dynamic>> _chartData = [];
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadDataFromSheet();
  }

  Future<void> _loadDataFromSheet() async {
    // URL Anda sudah dimasukkan di sini
    const String sheetUrl =
        'https://docs.google.com/spreadsheets/d/e/2PACX-1vQU3CmgfVA-_UIGXWTv6mHfm2ETRwIV9iU1kas-5EiqOkt1NE4xe86-lc4xmEieoJ210BkhYrqAzU2d/pub?gid=1559255192&single=true&output=csv';

    try {
      final url = Uri.parse(sheetUrl);
      final response = await http.get(url);

      if (response.statusCode == 200) {
        // Data berhasil diambil dan di-decode
        final List<List<dynamic>> csvData = const CsvToListConverter().convert(
          response.body,
        );
        setState(() {
          _chartData = csvData;
        });
      } else {
        // Gagal mengambil data karena respons server tidak OK
        setState(() {
          _errorMessage =
              'Gagal memuat data. Status server: ${response.statusCode}';
        });
      }
    } catch (e) {
      // Terjadi error lain (misal: tidak ada koneksi internet)
      setState(() {
        _errorMessage = 'Tidak dapat terhubung. Periksa koneksi internet Anda.';
      });
    } finally {
      // Apapun hasilnya, proses loading selesai
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Grafik Plan RAB (Live)"),
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Theme.of(context).colorScheme.onPrimary,
      ),
      body: Center(child: _buildBody()),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          setState(() {
            _isLoading = true;
            _errorMessage = null;
            _chartData = [];
          });
          _loadDataFromSheet();
        },
        tooltip: 'Refresh Data',
        child: const Icon(Icons.refresh),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const CircularProgressIndicator();
    } else if (_errorMessage != null) {
      return Padding(
        padding: const EdgeInsets.all(16.0),
        child: Text(
          _errorMessage!,
          style: const TextStyle(color: Colors.red, fontSize: 16),
          textAlign: TextAlign.center,
        ),
      );
    } else if (_chartData.length <= 1) {
      // Cek jika data hanya berisi header atau kosong
      return const Text("Tidak ada data untuk ditampilkan.");
    } else {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: RabBarChart(csvData: _chartData),
      );
    }
  }
}
