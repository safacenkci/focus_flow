import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../../../../core/services/storage_service.dart';
import '../../../../injection_container.dart';

class StatsPage extends StatelessWidget {
  const StatsPage({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final history = sl<StorageService>().getHistory();
    final data = _processHistory(history);

    return Scaffold(
      appBar: AppBar(title: const Text('İstatistikler')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            const Text(
              'Haftalık Odaklanma Oturumları',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: BarChart(
                BarChartData(
                  alignment: BarChartAlignment.spaceAround,
                  maxY: (data.values.isEmpty ? 10 : data.values.reduce((a, b) => a > b ? a : b)).toDouble() + 5,
                  barTouchData: BarTouchData(
                    enabled: true,
                    touchTooltipData: BarTouchTooltipData(
                      tooltipBgColor: Colors.deepPurple,
                      getTooltipItem: (group, groupIndex, rod, rodIndex) {
                        return BarTooltipItem(
                          rod.toY.toInt().toString(),
                          const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                        );
                      },
                    ),
                  ),
                  titlesData: FlTitlesData(
                    show: true,
                    rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
                    bottomTitles: AxisTitles(
                      sideTitles: SideTitles(
                        showTitles: true,
                        getTitlesWidget: (double value, TitleMeta meta) {
                          final index = value.toInt();
                          if (index >= 0 && index < data.keys.length) {
                             // Format: YYYY-MM-DD -> DD/MM
                             final date = data.keys.elementAt(index);
                             final parts = date.split('-');
                             if (parts.length == 3) {
                               return Padding(
                                 padding: const EdgeInsets.only(top: 8.0),
                                 child: Text(
                                   '${parts[2]}/${parts[1]}',
                                   style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold),
                                 ),
                               );
                             }
                          }
                          return const Text('');
                        },
                      ),
                    ),
                  ),
                  borderData: FlBorderData(show: false),
                  gridData: FlGridData(show: false),
                  barGroups: data.entries.map((e) {
                    final index = data.keys.toList().indexOf(e.key);
                    return BarChartGroupData(
                      x: index,
                      barRods: [
                        BarChartRodData(
                          toY: e.value.toDouble(),
                          color: Colors.deepPurpleAccent,
                          width: 16,
                          borderRadius: const BorderRadius.vertical(top: Radius.circular(6)),
                        )
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildStatItem(
                      'Toplam Oturum',
                      sl<StorageService>().totalSessions.toString(),
                      Icons.check_circle_outline,
                    ),
                    _buildStatItem(
                      'Bu Hafta',
                      data.values.fold(0, (sum, item) => sum + item).toString(),
                      Icons.calendar_today,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 50),
          ],
        ),
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, size: 30, color: Colors.deepPurple),
        const SizedBox(height: 8),
        Text(
          value,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        Text(
          label,
          style: const TextStyle(color: Colors.grey),
        ),
      ],
    );
  }

  Map<String, int> _processHistory(Map<dynamic, dynamic> history) {
    // In a real app, logic to sort and fill missing days would be here
    // For now, sorting by key (date)
    final sortedKeys = history.keys.toList()..sort();
    final Map<String, int> sortedMap = {};
    for (var key in sortedKeys) {
      sortedMap[key.toString()] = history[key] as int;
    }
    // Take last 7
    if (sortedMap.length > 7) {
      final entries = sortedMap.entries.toList();
      final last7 = entries.sublist(entries.length - 7);
      return Map.fromEntries(last7);
    }
    return sortedMap;
  }
}
