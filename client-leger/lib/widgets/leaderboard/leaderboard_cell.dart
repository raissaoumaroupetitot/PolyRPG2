import 'package:flutter/material.dart';

class LeaderboardCell extends StatelessWidget {
  final String text;
  final int flex;
  final bool bold;

  const LeaderboardCell({
    super.key,
    required this.text,
    this.flex = 1,
    this.bold = false,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Text(
        text,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: TextStyle(
          color: Colors.white,
          fontWeight: bold ? FontWeight.bold : FontWeight.normal,
        ),
      ),
    );
  }
}
