import 'package:flutter/material.dart';
import 'package:rotfund/core/utils/responsive.dart';

class Activegroups extends StatelessWidget {
  final int pot;
  final String group;
  final double progress; // 0.0 – 1.0 (example: 0.45 = 45%)

  const Activegroups({
    super.key,
    required this.pot,
    required this.group,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = Theme.of(context).colorScheme;
    return Container(
      height: Responsive.height(130),
      width: Responsive.screenHeight(context),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: themeColor.onSecondaryContainer,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            offset: const Offset(0, 4),
            blurRadius: 10,
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          /// TITLE
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                group,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: themeColor.surface,
                ),
              ),

              /// Percentage Label
              Text(
                "${(progress * 100).toInt()}%",
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.blue.shade600,
                ),
              ),
            ],
          ),
          Text(
            "Your Net Turn",
            style: TextStyle(
              fontSize: Responsive.fontSize(16),
              color: Colors.grey.shade200,
            ),
          ),
          const SizedBox(height: 12),

          /// PROGRESS BAR
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 5,
              backgroundColor: Colors.grey.shade200,
              color: Colors.blue.shade600,
            ),
          ),

          /// INFO ROW
        ],
      ),
    );
  }
}
