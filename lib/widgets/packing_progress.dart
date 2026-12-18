import 'package:material_ui/material_ui.dart';

class PackingProgress extends StatelessWidget {
  final int packedItems;
  final int totalItems;

  const PackingProgress({
    super.key,
    required this.packedItems,
    required this.totalItems,
  });

  @override
  Widget build(BuildContext context) {
    final double progress = totalItems == 0
        ? 0.0
        : (packedItems / totalItems).clamp(0.0, 1.0).toDouble();

    return Card(
      color: const Color(0xFFF0F8F5),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Row(
              children: [
                Icon(
                  Icons.luggage,
                  color: Color(0xFF187566),
                ),
                SizedBox(width: 10),
                Text(
                  'Packing Progress',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('$packedItems of $totalItems items packed'),
                Text(
                  '${(progress * 100).round()}%',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF187566),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: const Color(0xFFD4E7E0),
              color: const Color(0xFF187566),
            ),
          ],
        ),
      ),
    );
  }
}
