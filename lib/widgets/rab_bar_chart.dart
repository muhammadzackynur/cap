// lib/widgets/rab_bar_chart.dart

import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';

// Model untuk menyimpan data yang sudah diolah
class ProcessedChartData {
  final List<String> stoLabels;
  final List<double> materialValues;
  final List<double> jasaValues;
  final List<double> totalValues;
  final double maxY;

  ProcessedChartData({
    required this.stoLabels,
    required this.materialValues,
    required this.jasaValues,
    required this.totalValues,
    required this.maxY,
  });
}

class RabBarChart extends StatefulWidget {
  final List<List<dynamic>> csvData;

  const RabBarChart({super.key, required this.csvData});

  @override
  State<RabBarChart> createState() => _RabBarChartState();
}

class _RabBarChartState extends State<RabBarChart> {
  late ProcessedChartData processedData;

  @override
  void initState() {
    super.initState();
    processedData = _processCsvData(widget.csvData);
  }

  // Fungsi inti untuk memproses data mentah dari CSV
  ProcessedChartData _processCsvData(List<List<dynamic>> data) {
    if (data.length < 2) {
      return ProcessedChartData(
        stoLabels: [],
        materialValues: [],
        jasaValues: [],
        totalValues: [],
        maxY: 0,
      );
    }

    // Asumsi indeks kolom berdasarkan file Anda:
    const int stoIndex = 3;
    const int materialIndex = 30;
    const int jasaIndex = 31;
    const int totalIndex = 32;

    final Map<String, Map<String, double>> groupedData = {};
    double overallMaxY = 0;

    // Mulai dari baris ke-1 untuk melewati header
    for (int i = 1; i < data.length; i++) {
      final row = data[i];

      // Pastikan baris memiliki cukup kolom
      if (row.length > totalIndex) {
        final String sto = row[stoIndex]?.toString().trim() ?? 'Unknown';

        // Fungsi bantu untuk parse nilai Rupiah menjadi double
        double parseCurrency(dynamic value) {
          if (value == null) return 0.0;
          final String stringValue = value.toString().replaceAll(
            RegExp(r'[^0-9]'),
            '',
          );
          return double.tryParse(stringValue) ?? 0.0;
        }

        final double material = parseCurrency(row[materialIndex]);
        final double jasa = parseCurrency(row[jasaIndex]);
        final double total = parseCurrency(row[totalIndex]);

        if (sto.isNotEmpty && sto.toUpperCase() != 'STO') {
          groupedData.putIfAbsent(
            sto,
            () => {'material': 0.0, 'jasa': 0.0, 'total': 0.0},
          );
          groupedData[sto]!['material'] =
              (groupedData[sto]!['material'] ?? 0.0) + material;
          groupedData[sto]!['jasa'] = (groupedData[sto]!['jasa'] ?? 0.0) + jasa;
          groupedData[sto]!['total'] =
              (groupedData[sto]!['total'] ?? 0.0) + total;
        }
      }
    }

    final List<String> stoLabels = groupedData.keys.toList();
    final List<double> materialValues = stoLabels
        .map((sto) => groupedData[sto]!['material']!)
        .toList();
    final List<double> jasaValues = stoLabels
        .map((sto) => groupedData[sto]!['jasa']!)
        .toList();
    final List<double> totalValues = stoLabels
        .map((sto) => groupedData[sto]!['total']!)
        .toList();

    // Cari nilai tertinggi untuk skala Y-axis
    for (var val in totalValues) {
      if (val > overallMaxY) {
        overallMaxY = val;
      }
    }

    return ProcessedChartData(
      stoLabels: stoLabels,
      materialValues: materialValues,
      jasaValues: jasaValues,
      totalValues: totalValues,
      maxY: overallMaxY * 1.1, // Tambahkan 10% padding
    );
  }

  @override
  Widget build(BuildContext context) {
    if (processedData.stoLabels.isEmpty) {
      return const Center(
        child: Text("Data tidak valid atau tidak bisa diproses."),
      );
    }
    return AspectRatio(
      aspectRatio: 1.5,
      child: Card(
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: BarChart(
            BarChartData(
              maxY: processedData.maxY,
              barTouchData: _buildBarTouchData(),
              titlesData: _buildTitlesData(),
              borderData: FlBorderData(show: false),
              barGroups: List.generate(
                processedData.stoLabels.length,
                (index) => makeGroupData(
                  index,
                  processedData.materialValues[index],
                  processedData.jasaValues[index],
                  processedData.totalValues[index],
                ),
              ),
              gridData: FlGridData(
                show: true,
                drawVerticalLine: false,
                getDrawingHorizontalLine: (value) =>
                    FlLine(color: Colors.grey.shade300, strokeWidth: 0.8),
              ),
              alignment: BarChartAlignment.spaceAround,
            ),
          ),
        ),
      ),
    );
  }

  // Konfigurasi untuk grup bar
  BarChartGroupData makeGroupData(int x, double y1, double y2, double y3) {
    return BarChartGroupData(
      barsSpace: 5,
      x: x,
      barRods: [
        BarChartRodData(
          toY: y1,
          color: Colors.blue.shade400,
          width: 16,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(4),
            topRight: Radius.circular(4),
          ),
        ),
        BarChartRodData(
          toY: y2,
          color: Colors.orange.shade400,
          width: 16,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(4),
            topRight: Radius.circular(4),
          ),
        ),
        BarChartRodData(
          toY: y3,
          color: Colors.green.shade400,
          width: 16,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(4),
            topRight: Radius.circular(4),
          ),
        ),
      ],
    );
  }

  // Konfigurasi untuk judul sumbu X dan Y
  FlTitlesData _buildTitlesData() {
    return FlTitlesData(
      show: true,
      rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
      bottomTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 42,
          getTitlesWidget: (double value, TitleMeta meta) {
            final text = processedData.stoLabels[value.toInt()];
            return SideTitleWidget(
              axisSide: meta.axisSide,
              angle: -0.7, // Rotate labels
              space: 8.0,
              child: Text(
                text,
                style: const TextStyle(
                  color: Colors.black,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            );
          },
        ),
      ),
      leftTitles: AxisTitles(
        sideTitles: SideTitles(
          showTitles: true,
          reservedSize: 40,
          getTitlesWidget: (value, meta) {
            String text;
            if (value == 0)
              text = '0';
            else if (value >= 1e9)
              text = '${(value / 1e9).toStringAsFixed(1)} M'; // Miliar
            else if (value >= 1e6)
              text = '${(value / 1e6).toStringAsFixed(0)} Jt'; // Juta
            else
              text = value.toStringAsFixed(0);
            return Text(
              text,
              style: const TextStyle(color: Colors.black, fontSize: 12),
              textAlign: TextAlign.left,
            );
          },
        ),
      ),
    );
  }

  // Konfigurasi untuk tooltip saat bar disentuh
  BarTouchData _buildBarTouchData() {
    final formatCurrency = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return BarTouchData(
      touchTooltipData: BarTouchTooltipData(
        getTooltipColor: (group) => Colors.blueGrey, // <-- INI PERBAIKANNYA
        getTooltipItem: (group, groupIndex, rod, rodIndex) {
          String label;
          switch (rodIndex) {
            case 0:
              label = 'Material';
              break;
            case 1:
              label = 'Jasa';
              break;
            case 2:
              label = 'Total';
              break;
            default:
              throw Error();
          }
          return BarTooltipItem(
            '$label\n',
            const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            children: <TextSpan>[
              TextSpan(
                text: formatCurrency.format(rod.toY),
                style: const TextStyle(
                  color: Colors.yellow,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
