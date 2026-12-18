import 'package:material_ui/material_ui.dart';
import '../models/itinerary.dart';
import '../models/trip.dart';
import '../theme/app_theme.dart';

class ItineraryScreen extends StatelessWidget {
  final Trip trip;
  final List<Itinerary> items;
  final Future<void> Function(Itinerary) onSave;
  final Future<void> Function(String) onDelete;

  const ItineraryScreen({
    super.key,
    required this.trip,
    required this.items,
    required this.onSave,
    required this.onDelete,
  });

  Future<void> _openForm(
      BuildContext context, [
        Itinerary? item,
      ]) async {
    final result = await Navigator.push<Itinerary>(
      context,
      MaterialPageRoute(
        builder: (_) => ItineraryForm(trip: trip, item: item),
      ),
    );

    if (result == null || !context.mounted) return;

    try {
      await onSave(result);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to save activity')),
      );
    }
  }

  Future<void> _delete(
      BuildContext context,
      Itinerary item,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Activity?'),
        content: Text('Remove "${item.activity}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !context.mounted) return;

    try {
      await onDelete(item.id);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to delete activity')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final activities = items
        .where((item) => item.tripId == trip.id)
        .toList()
      ..sort((a, b) {
        final result = a.date.compareTo(b.date);
        return result == 0 ? a.time.compareTo(b.time) : result;
      });

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            trip.destination,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: AppTheme.darkTeal,
            ),
          ),
          const Text('Your daily travel plans'),
          const SizedBox(height: 20),

          if (activities.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(
                    Icons.calendar_month,
                    size: 64,
                    color: AppTheme.primary,
                  ),
                  SizedBox(height: 16),
                  Text('No activities planned yet.'),
                ],
              ),
            ),

          ...activities.map(
                (item) => Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: AppTheme.mint,
                  child: Text('${item.date.day}'),
                ),
                title: Text(item.activity),
                subtitle: Text(
                  '${item.location}\n'
                      '${item.date.day}/${item.date.month}/${item.date.year}'
                      ' • ${item.time}'
                      '${item.notes.isEmpty ? '' : '\n${item.notes}'}',
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (action) {
                    if (action == 'edit') {
                      _openForm(context, item);
                    } else {
                      _delete(context, item);
                    }
                  },
                  itemBuilder: (_) => const [
                    PopupMenuItem(
                      value: 'edit',
                      child: Text('Edit'),
                    ),
                    PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete'),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SizedBox(height: 80),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(context),
        icon: const Icon(Icons.add),
        label: const Text('Add Activity'),
      ),
    );
  }
}

class ItineraryForm extends StatefulWidget {
  final Trip trip;
  final Itinerary? item;

  const ItineraryForm({
    super.key,
    required this.trip,
    this.item,
  });

  @override
  State<ItineraryForm> createState() => _ItineraryFormState();
}

class _ItineraryFormState extends State<ItineraryForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _activity;
  late final TextEditingController _location;
  late final TextEditingController _notes;

  late DateTime _date;
  TimeOfDay _time = const TimeOfDay(hour: 9, minute: 0);

  @override
  void initState() {
    super.initState();

    final item = widget.item;

    _activity = TextEditingController(
      text: item?.activity ?? '',
    );
    _location = TextEditingController(
      text: item?.location ?? '',
    );
    _notes = TextEditingController(
      text: item?.notes ?? '',
    );

    _date = DateUtils.dateOnly(
      item?.date ?? widget.trip.startDate,
    );

    final start = DateUtils.dateOnly(widget.trip.startDate);
    final end = DateUtils.dateOnly(widget.trip.endDate);

    if (_date.isBefore(start)) _date = start;
    if (_date.isAfter(end)) _date = end;

    if (item != null) {
      final parts = item.time.split(':');

      if (parts.length == 2) {
        final hour = int.tryParse(parts[0]);
        final minute = int.tryParse(parts[1]);

        if (hour != null &&
            minute != null &&
            hour >= 0 &&
            hour < 24 &&
            minute >= 0 &&
            minute < 60) {
          _time = TimeOfDay(hour: hour, minute: minute);
        }
      }
    }
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateUtils.dateOnly(widget.trip.startDate),
      lastDate: DateUtils.dateOnly(widget.trip.endDate),
    );

    if (selected != null && mounted) {
      setState(() => _date = selected);
    }
  }

  Future<void> _pickTime() async {
    final selected = await showTimePicker(
      context: context,
      initialTime: _time,
    );

    if (selected != null && mounted) {
      setState(() => _time = selected);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    final hour = _time.hour.toString().padLeft(2, '0');
    final minute = _time.minute.toString().padLeft(2, '0');

    Navigator.pop(
      context,
      Itinerary(
        id: widget.item?.id ?? '',
        tripId: widget.trip.id,
        activity: _activity.text.trim(),
        location: _location.text.trim(),
        date: _date,
        time: '$hour:$minute',
        notes: _notes.text.trim(),
      ),
    );
  }

  @override
  void dispose() {
    _activity.dispose();
    _location.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.item == null ? 'Add Activity' : 'Edit Activity',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _field(_activity, 'Activity'),
            const SizedBox(height: 16),
            _field(_location, 'Location'),
            const SizedBox(height: 16),

            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Activity date'),
                subtitle: Text(
                  '${_date.day}/${_date.month}/${_date.year}',
                ),
                onTap: _pickDate,
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(Icons.access_time),
                title: const Text('Activity time'),
                subtitle: Text(_time.format(context)),
                onTap: _pickTime,
              ),
            ),

            const SizedBox(height: 16),
            TextFormField(
              controller: _notes,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: const Text('Save Activity'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
      TextEditingController controller,
      String label,
      ) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: const OutlineInputBorder(),
      ),
      validator: (value) {
        if (value == null || value.trim().isEmpty) {
          return '$label is required';
        }
        return null;
      },
    );
  }
}
