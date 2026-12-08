import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../models/dashboard_overview_model.dart';

class DashboardCharts extends StatelessWidget {
  final DashboardOverviewModel data;

  const DashboardCharts({super.key, required this.data});

  static const Color blue = Color(0xFF1565C0);
  static const Color green = Color(0xFF16A34A);
  static const Color red = Color(0xFFDC2626);
  static const Color orange = Color(0xFFF59E0B);

  @override
  Widget build(BuildContext context) {
    final otherOrders =
        (data.totalOrders - data.completedOrders - data.cancelledOrders).clamp(
          0,
          1 << 30,
        );

    final offlineDrivers = (data.totalDrivers - data.onlineDrivers).clamp(
      0,
      1 << 30,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 800;

        final orderChart = _chartCard(
          title: 'Cơ cấu trạng thái đơn hàng',
          subtitle: 'Dựa trên tổng số đơn hàng',
          child: _buildOrderChart(otherOrders),
        );

        final driverChart = _chartCard(
          title: 'Tình trạng tài xế',
          subtitle: 'Trực tuyến và chưa trực tuyến',
          child: _buildDriverChart(offlineDrivers),
        );

        if (isWide) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: orderChart),
              const SizedBox(width: 16),
              Expanded(child: driverChart),
            ],
          );
        }

        return Column(
          children: [orderChart, const SizedBox(height: 16), driverChart],
        );
      },
    );
  }

  Widget _chartCard({
    required String title,
    required String subtitle,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE8EDF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: Color(0xFF1E293B),
            ),
          ),
          const SizedBox(height: 5),
          Text(
            subtitle,
            style: const TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
          ),
          const SizedBox(height: 22),
          child,
        ],
      ),
    );
  }

  Widget _buildOrderChart(int otherOrders) {
    final values = [data.completedOrders, data.cancelledOrders, otherOrders];

    final total = values.fold<int>(0, (sum, item) => sum + item);

    final colors = [green, red, orange];
    final labels = ['Hoàn thành', 'Đã hủy', 'Khác'];

    return Column(
      children: [
        SizedBox(
          height: 190,
          child: total == 0
              ? const Center(
                  child: Text(
                    'Chưa có dữ liệu đơn hàng',
                    style: TextStyle(color: Color(0xFF94A3B8)),
                  ),
                )
              : PieChart(
                  PieChartData(
                    sectionsSpace: 3,
                    centerSpaceRadius: 48,
                    sections: List.generate(3, (index) {
                      final value = values[index];

                      if (value == 0) {
                        return PieChartSectionData(
                          value: 0,
                          color: colors[index],
                          showTitle: false,
                        );
                      }

                      final percent = value / total * 100;

                      return PieChartSectionData(
                        value: value.toDouble(),
                        color: colors[index],
                        radius: 58,
                        title: '${percent.toStringAsFixed(0)}%',
                        titleStyle: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      );
                    }),
                  ),
                ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 16,
          runSpacing: 10,
          children: List.generate(3, (index) {
            return _legendItem(colors[index], labels[index], values[index]);
          }),
        ),
      ],
    );
  }

  Widget _buildDriverChart(int offlineDrivers) {
    final values = [data.onlineDrivers, offlineDrivers];

    final colors = [green, blue];
    final labels = ['Trực tuyến', 'Chưa trực tuyến'];

    final maxValue = data.totalDrivers <= 0
        ? 1.0
        : data.totalDrivers.toDouble();

    return Column(
      children: [
        SizedBox(
          height: 190,
          child: BarChart(
            BarChartData(
              maxY: maxValue,
              minY: 0,
              alignment: BarChartAlignment.spaceAround,
              gridData: const FlGridData(show: true, drawVerticalLine: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                rightTitles: const AxisTitles(
                  sideTitles: SideTitles(showTitles: false),
                ),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 34,
                    getTitlesWidget: (value, meta) {
                      return Text(
                        value.toInt().toString(),
                        style: const TextStyle(
                          fontSize: 10,
                          color: Color(0xFF94A3B8),
                        ),
                      );
                    },
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    getTitlesWidget: (value, meta) {
                      final index = value.toInt();

                      if (index < 0 || index >= labels.length) {
                        return const SizedBox.shrink();
                      }

                      return Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          labels[index],
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ),
              barGroups: List.generate(2, (index) {
                return BarChartGroupData(
                  x: index,
                  barRods: [
                    BarChartRodData(
                      toY: values[index].toDouble(),
                      color: colors[index],
                      width: 38,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(6),
                      ),
                    ),
                  ],
                );
              }),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Wrap(
          spacing: 16,
          children: [
            _legendItem(green, 'Trực tuyến', values[0]),
            _legendItem(blue, 'Chưa trực tuyến', values[1]),
          ],
        ),
      ],
    );
  }

  Widget _legendItem(Color color, String label, int value) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(3),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          '$label: $value',
          style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
        ),
      ],
    );
  }
}
