import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

class WeeklyLineChart extends StatelessWidget {
  final List<double> predictions;

  const WeeklyLineChart({super.key, required this.predictions});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 250,
      child: LineChart(
        LineChartData(
          gridData: FlGridData(show: true),
          titlesData: FlTitlesData(
            leftTitles: AxisTitles(
              sideTitles: SideTitles(showTitles: true),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                getTitlesWidget: (value, _) =>
                    Text("D${value.toInt() + 1}"),
              ),
            ),
          ),
          borderData: FlBorderData(show: true),
          lineBarsData: [
            LineChartBarData(
              spots: List.generate(
                predictions.length,
                    (i) => FlSpot(i.toDouble(), predictions[i]),
              ),
              isCurved: true,
              dotData: FlDotData(show: true),
              color: Colors.blue,
              barWidth: 3,
            ),
          ],
        ),
      ),
    );
  }
}
