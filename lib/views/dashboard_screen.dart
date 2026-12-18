import 'package:material_ui/material_ui.dart';
import '../models/trip.dart';
import '../theme/app_theme.dart';
import '../widgets/budget_summary.dart';

class DashboardScreen extends StatelessWidget {
  final List<Trip> trips;
  final double totalSpent;
  final void Function(int) onNavigate;

  const DashboardScreen({
    super.key,
    required this.trips,
    required this.totalSpent,
    required this.onNavigate,
  });

  @override
  Widget build(BuildContext context) {
    final totalBudget = trips.fold<double>(
      0,
          (total, trip) => total + trip.budget,
    );

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final upcomingTrips = trips
        .where((trip) => !trip.startDate.isBefore(today))
        .toList()
      ..sort((a, b) => a.startDate.compareTo(b.startDate));

    final Trip? nextTrip =
    upcomingTrips.isEmpty ? null : upcomingTrips.first;

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'Your next adventure',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.bold,
            color: AppTheme.darkTeal,
          ),
        ),
        const SizedBox(height: 6),
        const Text('Plan, explore and make memories.'),
        const SizedBox(height: 24),

        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: AppTheme.primary,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.flight_takeoff,
                color: Colors.white,
                size: 36,
              ),
              const SizedBox(height: 16),
              Text(
                nextTrip?.destination ?? 'Where to next?',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                nextTrip == null
                    ? 'Start planning your next journey.'
                    : '${nextTrip.startDate.difference(today).inDays} days until departure',
                style: const TextStyle(color: Colors.white),
              ),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () => onNavigate(1),
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppTheme.darkTeal,
                ),
                child: Text(
                  nextTrip == null
                      ? 'Plan a Trip'
                      : 'View My Trips',
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 24),
        BudgetSummary(
          budget: totalBudget,
          spent: totalSpent,
        ),

        const SizedBox(height: 24),
        const Text(
          'Travel Essentials',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 10),

        _shortcut(Icons.flight, 'My Trips', 1),
        _shortcut(Icons.calendar_month, 'Itinerary', 2),
        _shortcut(Icons.account_balance_wallet, 'Expenses', 3),
        _shortcut(Icons.luggage, 'Packing Checklist', 4),
        _shortcut(Icons.auto_stories, 'Travel Journal', 5),
      ],
    );
  }

  Widget _shortcut(IconData icon, String title, int index) {
    return Card(
      child: ListTile(
        leading: Icon(icon, color: AppTheme.primary),
        title: Text(title),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => onNavigate(index),
      ),
    );
  }
}
