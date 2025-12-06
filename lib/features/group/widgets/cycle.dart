import 'package:flutter/material.dart';
import 'package:rotfund/core/utils/responsive.dart';

class ContributionCycleProgress extends StatelessWidget {
  final int totalMembers;
  final int currentTurn;
  final double progress; // 0.0 – 1.0 (example: 0.45 = 45%)

  const ContributionCycleProgress({
    super.key,
    required this.totalMembers,
    required this.currentTurn,
    required this.progress,
  });

  @override
  Widget build(BuildContext context) {
    final themeColor = Theme.of(context).colorScheme;
    return Container(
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
                "Contribution Cycle",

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

          const SizedBox(height: 12),

          /// PROGRESS BAR
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.grey.shade200,
              color: Colors.blue.shade600,
            ),
          ),

          const SizedBox(height: 16),

          /// INFO ROW
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              /// Total members
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Your Net Turn",
                    style: TextStyle(
                      fontSize: Responsive.fontSize(16),
                      color: Colors.grey.shade200,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        "¢500",
                        style: TextStyle(
                          fontSize: Responsive.fontSize(32),
                          color: themeColor.surface,
                        ),
                      ),
                    ],
                  ),
                  Text(
                    "December 23, 2025",
                    style: TextStyle(
                      fontSize: Responsive.fontSize(16),
                      color: themeColor.secondary,
                    ),
                  ),
                ],
              ),

              /// Current turn
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Container(
                        height: Responsive.height(45),
                        width: Responsive.width(45),
                        decoration: BoxDecoration(
                          color: Colors.green.withValues(alpha: 0.2),
                          borderRadius: BorderRadius.circular(50),
                        ),
                        child: Icon(
                          Icons.card_giftcard_sharp,
                          size: 24,
                          color: Colors.green.shade600,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}
