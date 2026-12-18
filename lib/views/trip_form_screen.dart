import 'package:material_ui/material_ui.dart';
import '../models/trip.dart';

class TripFormScreen extends StatefulWidget {
  final Trip? trip;

  const TripFormScreen({super.key, this.trip});

  @override
  State<TripFormScreen> createState() => _TripFormScreenState();
}

class _TripFormScreenState extends State<TripFormScreen> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _title;
  late final TextEditingController _destination;
  late final TextEditingController _budget;
  late final TextEditingController _notes;

  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();

    final trip = widget.trip;

    _title = TextEditingController(text: trip?.title ?? '');
    _destination = TextEditingController(
      text: trip?.destination ?? '',
    );
    _budget = TextEditingController(
      text: trip?.budget.toString() ?? '',
    );
    _notes = TextEditingController(text: trip?.notes ?? '');

    _startDate = trip?.startDate ?? DateTime.now();
    _endDate = trip?.endDate ??
        _startDate.add(const Duration(days: 1));
  }

  Future<void> _selectDate(bool isStartDate) async {
    final selected = await showDatePicker(
      context: context,
      initialDate: isStartDate ? _startDate : _endDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (selected == null || !mounted) return;

    setState(() {
      if (isStartDate) {
        _startDate = selected;

        if (_endDate.isBefore(_startDate)) {
          _endDate = _startDate;
        }
      } else {
        _endDate = selected;
      }
    });
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    if (_endDate.isBefore(_startDate)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('End date cannot be before start date'),
        ),
      );
      return;
    }

    final trip = Trip(
      id: widget.trip?.id ?? '',
      title: _title.text.trim(),
      destination: _destination.text.trim(),
      startDate: _startDate,
      endDate: _endDate,
      budget: double.parse(_budget.text.trim()),
      notes: _notes.text.trim(),
    );

    Navigator.pop(context, trip);
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  void dispose() {
    _title.dispose();
    _destination.dispose();
    _budget.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.trip == null ? 'Plan a Trip' : 'Edit Trip',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _field(_title, 'Trip title', Icons.flight),
            const SizedBox(height: 16),
            _field(
              _destination,
              'Destination',
              Icons.location_on_outlined,
            ),
            const SizedBox(height: 16),

            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Departure date'),
                subtitle: Text(_formatDate(_startDate)),
                onTap: () => _selectDate(true),
              ),
            ),

            Card(
              child: ListTile(
                leading: const Icon(Icons.event),
                title: const Text('Return date'),
                subtitle: Text(_formatDate(_endDate)),
                onTap: () => _selectDate(false),
              ),
            ),

            const SizedBox(height: 16),
            TextFormField(
              controller: _budget,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Budget (LKR)',
                prefixIcon: Icon(Icons.account_balance_wallet),
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final amount = double.tryParse(value?.trim() ?? '');

                if (amount == null ||
                    !amount.isFinite ||
                    amount < 0) {
                  return 'Enter a valid budget';
                }

                return null;
              },
            ),

            const SizedBox(height: 16),
            TextFormField(
              controller: _notes,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Travel notes (optional)',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: _save,
              icon: const Icon(Icons.check),
              label: const Text('Save Trip'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.all(16),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
      TextEditingController controller,
      String label,
      IconData icon,
      ) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon),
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
