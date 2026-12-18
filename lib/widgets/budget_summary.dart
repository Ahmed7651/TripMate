import 'package:material_ui/material_ui.dart';

class BudgetSummary extends StatelessWidget {
  final double budget;
  final double spent;

  const BudgetSummary({
    super.key,
    required this.budget,
    required this.spent,
  });

  @override
  Widget build(BuildContext context) {
    final double remaining = budget - spent;
    final double progress = budget > 0
        ? (spent / budget).clamp(0.0, 1.0).toDouble()
        : 0.0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF103F3B),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Travel Budget',
            style: TextStyle(color: Color(0xFFC6E4D8)),
          ),
          const SizedBox(height: 8),
          Text(
            'LKR ${budget.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          const SizedBox(height: 18),
          LinearProgressIndicator(
            value: progress,
            minHeight: 10,
            color: const Color(0xFFA9E6C8),
            backgroundColor: const Color(0xFF35625B),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _amount('Total spent', spent),
              _amount('Remaining', remaining),
            ],
          ),
        ],
      ),
    );
  }

  Widget _amount(String label, double amount) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Color(0xFFC6E4D8)),
        ),
        const SizedBox(height: 4),
        Text(
          amount.toStringAsFixed(2),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: amount < 0
                ? Colors.orangeAccent
                : Colors.white,
          ),
        ),
      ],
    );
  }
}
