import 'package:flutter/material.dart';

class WeatherDetailItem extends StatelessWidget {
  final String icon;
  final String title;
  final String value;

  const WeatherDetailItem({
    super.key,
    required this.icon,
    required this.title,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          icon,
          style: TextStyle(fontSize: 28),
        ),
        SizedBox(height: 8),
        Text(
          title,
          style: TextStyle(color: Colors.white70, fontSize: 16),
        ),
        SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }
}
