import 'package:flutter/material.dart';
import 'theme.dart';

class InfoCard extends StatelessWidget {
  final String title;
  final String value;
  final String unit;
  final IconData icon;
  final Color iconColor;

  const InfoCard({
    super.key,
    required this.title,
    required this.value,
    required this.unit,
    required this.icon,
    required this.iconColor, // Default color
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: numberBackgroundColor, // Using a theme color
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 42, color: iconColor),
          SizedBox(height: 4),
          Text(
            '$value $unit',
            style: whiteTextStyle.copyWith(fontSize: 22, fontWeight: semiBold),
          ),
          const SizedBox(height: 4),
          Text(title, style: greyTextStyle.copyWith(fontSize: 14)),
        ],
      ),
    );
  }
}

class HistoryCard extends StatelessWidget {
  final String time;
  final String bpm;
  final String temp;
  final String breath;
  final String co2;
  final String condition;

  const HistoryCard({
    super.key,
    required this.time,
    required this.bpm,
    required this.temp,
    required this.breath,
    required this.co2,
    required this.condition,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Text(
          time,
          style: whiteTextStyle.copyWith(
            fontSize: 16,
            fontWeight: semiBold,
            color: Colors.grey.shade300,
          ),
        ),
        VerticalDivider(color: Colors.white, width: 2),
        SizedBox(width: 8),
        Icon(Icons.favorite_border, color: Colors.red, size: 24),
        Text(bpm, style: whiteTextStyle.copyWith(fontSize: 16)),
        SizedBox(width: 8),
        Icon(Icons.thermostat, color: Colors.orange),
        Text(temp, style: whiteTextStyle.copyWith(fontSize: 16)),
        SizedBox(width: 8),
        Icon(Icons.air, color: Colors.blue),
        Text(breath, style: whiteTextStyle.copyWith(fontSize: 16)),
        SizedBox(width: 8),
        Icon(Icons.waves, color: Colors.grey),
        Text(co2, style: whiteTextStyle.copyWith(fontSize: 16)),
        SizedBox(width: 12),
        Text(condition, style: whiteTextStyle.copyWith(fontSize: 16)),
      ],
    );
  }
}
