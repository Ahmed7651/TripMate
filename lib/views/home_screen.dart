import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../theme/app_theme.dart';
import '../viewmodels/travel_viewmodel.dart';

import 'dashboard_screen.dart';
import 'trips_screen.dart';
import 'itinerary_screen.dart';
import 'expenses_screen.dart';
import 'packing_screen.dart';
import 'journal_screen.dart';

class HomeScreen extends StatefulWidget {
  final Future<void> Function() onLogout;

  const HomeScreen({
    super.key,
    required this.onLogout,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _index = 0;

  final List<String> _titles = [
    'TripMate',
    'My Trips',
    'Itinerary',
    'Travel Expenses',
    'Packing Checklist',
    'Travel Journal',
  ];

  void _navigate(int index) {
    setState(() => _index = index);
  }

  Future<void> _openMore() async {
    final selected = await showModalBottomSheet<int>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.account_balance_wallet),
                title: const Text('Travel Expenses'),
                onTap: () => Navigator.pop(sheetContext, 3),
              ),
              ListTile(
                leading: const Icon(Icons.luggage),
                title: const Text('Packing Checklist'),
                onTap: () => Navigator.pop(sheetContext, 4),
              ),
              ListTile(
                leading: const Icon(Icons.auto_stories),
                title: const Text('Travel Journal'),
                onTap: () => Navigator.pop(sheetContext, 5),
              ),
            ],
          ),
        ),
      ),
    );

    if (selected != null && mounted) {
      _navigate(selected);
    }
  }

  Future<void> _logout(TravelViewModel vm) async {
    if (vm.hasPendingWrites) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Wait for pending changes to synchronise before signing out.',
          ),
        ),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Sign Out?'),
        content: const Text(
          'Are you sure you want to sign out?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Sign Out'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await widget.onLogout();
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to sign out')),
      );
    }
  }

  Widget _screen(TravelViewModel vm) {
    if (_index == 0) {
      return DashboardScreen(
        trips: vm.trips,
        totalSpent: vm.totalSpent,
        onNavigate: _navigate,
      );
    }

    if (_index == 1) {
      return TripsScreen(
        trips: vm.trips,
        onSave: vm.saveTrip,
        onDelete: vm.deleteTrip,
        onSelect: (trip) {
          vm.selectTrip(trip);
          _navigate(2);
        },
      );
    }

    final trip = vm.selectedTrip;

    if (trip == null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.flight_takeoff,
              size: 72,
              color: AppTheme.primary,
            ),
            const SizedBox(height: 16),
            const Text('Create a trip to use this feature.'),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => _navigate(1),
              child: const Text('My Trips'),
            ),
          ],
        ),
      );
    }

    switch (_index) {
      case 2:
        return ItineraryScreen(
          trip: trip,
          items: vm.itineraries,
          onSave: vm.saveItinerary,
          onDelete: vm.deleteItinerary,
        );

      case 3:
        return ExpensesScreen(
          trip: trip,
          expenses: vm.expenses,
          onSave: vm.saveExpense,
          onDelete: vm.deleteExpense,
        );

      case 4:
        return PackingScreen(
          trip: trip,
          items: vm.packingItems,
          onSave: vm.savePackingItem,
          onDelete: vm.deletePackingItem,
        );

      default:
        return JournalScreen(
          trip: trip,
          entries: vm.journalEntries,
          onSave: vm.saveJournalEntry,
          onDelete: vm.deleteJournalEntry,
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TravelViewModel>();

    String status;
    IconData statusIcon;

    if (vm.error != null) {
      status = vm.error!;
      statusIcon = Icons.error_outline;
    } else if (vm.hasPendingWrites) {
      status = 'Changes pending sync';
      statusIcon = Icons.sync;
    } else if (vm.isFromCache) {
      status = 'Showing cached data';
      statusIcon = Icons.cloud_off;
    } else if (vm.isLoading) {
      status = 'Loading travel records';
      statusIcon = Icons.sync;
    } else {
      status = 'Data synchronised';
      statusIcon = Icons.cloud_done;
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _titles[_index],
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppTheme.darkTeal,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Sign out',
            icon: const Icon(Icons.logout),
            onPressed: () => _logout(vm),
          ),
        ],
      ),

      body: Column(
        children: [
          Container(
            width: double.infinity,
            color: AppTheme.mint,
            padding: const EdgeInsets.all(10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  statusIcon,
                  size: 18,
                  color: AppTheme.darkTeal,
                ),
                const SizedBox(width: 8),
                Flexible(child: Text(status)),
              ],
            ),
          ),

          if (_index >= 2 && vm.selectedTrip != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 20,
                vertical: 8,
              ),
              child: DropdownButton<String>(
                isExpanded: true,
                value: vm.selectedTrip!.id,
                items: vm.trips.map((trip) {
                  return DropdownMenuItem<String>(
                    value: trip.id,
                    child: Text(
                      trip.title,
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value == null) return;

                  final trip = vm.trips.firstWhere(
                        (trip) => trip.id == value,
                  );

                  vm.selectTrip(trip);
                },
              ),
            ),

          Expanded(
            child: vm.isLoading
                ? const Center(
              child: CircularProgressIndicator(),
            )
                : _screen(vm),
          ),
        ],
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: _index >= 3 ? 3 : _index,
        onDestinationSelected: (index) {
          if (index == 3) {
            _openMore();
          } else {
            _navigate(index);
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.flight_outlined),
            selectedIcon: Icon(Icons.flight),
            label: 'Trips',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month),
            label: 'Itinerary',
          ),
          NavigationDestination(
            icon: Icon(Icons.apps),
            label: 'More',
          ),
        ],
      ),
    );
  }
}
