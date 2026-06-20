import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class ShapBarChart extends StatelessWidget {
  final Map<String, double> shapValues;

  const ShapBarChart({super.key, required this.shapValues});

  @override
  Widget build(BuildContext context) {
    final entries = shapValues.entries.toList();

    return SizedBox(
      height: 300,
      child: BarChart(
        BarChartData(
          alignment: BarChartAlignment.spaceAround,
          barGroups: List.generate(
            entries.length,
                (i) => BarChartGroupData(
              x: i,
              barRods: [
                BarChartRodData(
                  toY: entries[i].value,
                  color: entries[i].value >= 0
                      ? Colors.green
                      : Colors.red,
                ),
              ],
            ),
          ),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) =>
                    Text(entries[value.toInt()].key),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
