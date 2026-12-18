import 'package:material_ui/material_ui.dart';
import '../models/trip.dart';
import '../theme/app_theme.dart';
import 'trip_form_screen.dart';

class TripsScreen extends StatelessWidget {
  final List<Trip> trips;
  final Future<void> Function(Trip) onSave;
  final Future<void> Function(String) onDelete;
  final void Function(Trip) onSelect;

  const TripsScreen({
    super.key,
    required this.trips,
    required this.onSave,
    required this.onDelete,
    required this.onSelect,
  });

  Future<void> _openForm(
      BuildContext context, [
        Trip? trip,
      ]) async {
    final result = await Navigator.push<Trip>(
      context,
      MaterialPageRoute(
        builder: (_) => TripFormScreen(trip: trip),
      ),
    );

    if (result == null || !context.mounted) return;

    try {
      await onSave(result);
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to save trip')),
      );
    }
  }

  Future<void> _deleteTrip(
      BuildContext context,
      Trip trip,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Trip?'),
        content: Text(
          'Are you sure you want to delete "${trip.title}" '
              'and its associated travel records?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text(
              'Delete',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await onDelete(trip.id);
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to delete trip')),
      );
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: trips.isEmpty
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.flight_takeoff,
                size: 80,
                color: AppTheme.primary,
              ),
              const SizedBox(height: 20),
              const Text(
                'Your adventure starts here',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Create your first trip to get started.',
              ),
              const SizedBox(height: 20),
              FilledButton(
                onPressed: () => _openForm(context),
                child: const Text('Plan a Trip'),
              ),
            ],
          ),
        ),
      )
          : ListView.builder(
        padding: const EdgeInsets.all(16),
        itemCount: trips.length,
        itemBuilder: (context, index) {
          final trip = trips[index];

          return Card(
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  ListTile(
                    leading: const CircleAvatar(
                      backgroundColor: AppTheme.mint,
                      child: Icon(
                        Icons.location_on,
                        color: AppTheme.primary,
                      ),
                    ),
                    title: Text(
                      trip.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    subtitle: Text(trip.destination),
                    onTap: () => onSelect(trip),
                    trailing: PopupMenuButton<String>(
                      onSelected: (action) {
                        if (action == 'edit') {
                          _openForm(context, trip);
                        } else {
                          _deleteTrip(context, trip);
                        }
                      },
                      itemBuilder: (_) => const [
                        PopupMenuItem(
                          value: 'edit',
                          child: Text('Edit Trip'),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Text('Delete Trip'),
                        ),
                      ],
                    ),
                  ),
                  const Divider(),
                  ListTile(
                    dense: true,
                    leading: const Icon(Icons.calendar_today),
                    title: Text(
                      '${_formatDate(trip.startDate)} - '
                          '${_formatDate(trip.endDate)}',
                    ),
                  ),
                  ListTile(
                    dense: true,
                    leading: const Icon(
                      Icons.account_balance_wallet,
                    ),
                    title: Text(
                      'LKR ${trip.budget.toStringAsFixed(2)}',
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('New Trip'),
      ),
    );
  }
}
