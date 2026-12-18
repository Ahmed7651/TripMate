import 'package:material_ui/material_ui.dart';
import '../models/journal_entry.dart';
import '../models/trip.dart';
import '../theme/app_theme.dart';

class JournalScreen extends StatelessWidget {
  final Trip trip;
  final List<JournalEntry> entries;
  final Future<void> Function(JournalEntry) onSave;
  final Future<void> Function(String) onDelete;

  const JournalScreen({
    super.key,
    required this.trip,
    required this.entries,
    required this.onSave,
    required this.onDelete,
  });

  Future<void> _openForm(
      BuildContext context, [
        JournalEntry? entry,
      ]) async {
    final result = await Navigator.push<JournalEntry>(
      context,
      MaterialPageRoute(
        builder: (_) => JournalForm(
          trip: trip,
          entry: entry,
        ),
      ),
    );

    if (result == null || !context.mounted) return;

    try {
      await onSave(result);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to save journal entry'),
        ),
      );
    }
  }

  Future<void> _delete(
      BuildContext context,
      JournalEntry entry,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Memory?'),
        content: Text('Remove "${entry.title}"?'),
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
      await onDelete(entry.id);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Unable to delete journal entry'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final records = entries
        .where((entry) => entry.tripId == trip.id)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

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
          const Text('Every journey has a story.'),
          const SizedBox(height: 24),

          if (records.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Column(
                children: [
                  Icon(
                    Icons.auto_stories,
                    size: 72,
                    color: AppTheme.primary,
                  ),
                  SizedBox(height: 16),
                  Text('Your travel memories will appear here.'),
                ],
              ),
            ),

          ...records.map(
                (entry) => Card(
              margin: const EdgeInsets.only(bottom: 16),
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            entry.title,
                            style: const TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        PopupMenuButton<String>(
                          onSelected: (action) {
                            if (action == 'edit') {
                              _openForm(context, entry);
                            } else {
                              _delete(context, entry);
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
                      ],
                    ),

                    Text(entry.location),
                    const SizedBox(height: 6),

                    Text(
                      '${entry.date.day}/${entry.date.month}/'
                          '${entry.date.year}',
                      style: const TextStyle(
                        color: AppTheme.primary,
                      ),
                    ),

                    const SizedBox(height: 12),

                    Chip(
                      label: Text(entry.mood),
                      backgroundColor: AppTheme.mint,
                    ),

                    const SizedBox(height: 12),
                    Text(entry.description),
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
        icon: const Icon(Icons.edit_note),
        label: const Text('New Memory'),
      ),
    );
  }
}

class JournalForm extends StatefulWidget {
  final Trip trip;
  final JournalEntry? entry;

  const JournalForm({
    super.key,
    required this.trip,
    this.entry,
  });

  @override
  State<JournalForm> createState() => _JournalFormState();
}

class _JournalFormState extends State<JournalForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _title;
  late final TextEditingController _location;
  late final TextEditingController _description;

  late DateTime _date;
  late String _mood;

  final List<String> _moods = [
    'Happy',
    'Excited',
    'Relaxed',
    'Adventurous',
    'Grateful',
    'Reflective',
    'Other',
  ];

  @override
  void initState() {
    super.initState();

    final entry = widget.entry;

    _title = TextEditingController(
      text: entry?.title ?? '',
    );
    _location = TextEditingController(
      text: entry?.location ?? '',
    );
    _description = TextEditingController(
      text: entry?.description ?? '',
    );

    _date = entry?.date ?? DateTime.now();
    _mood = entry?.mood ?? 'Happy';
  }

  Future<void> _pickDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (selected != null && mounted) {
      setState(() => _date = selected);
    }
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      JournalEntry(
        id: widget.entry?.id ?? '',
        tripId: widget.trip.id,
        title: _title.text.trim(),
        location: _location.text.trim(),
        description: _description.text.trim(),
        date: _date,
        mood: _mood,
      ),
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _location.dispose();
    _description.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.entry == null ? 'New Memory' : 'Edit Memory',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            _field(_title, 'Memory title'),
            const SizedBox(height: 16),
            _field(_location, 'Location'),
            const SizedBox(height: 16),

            DropdownButtonFormField<String>(
              initialValue: _mood,
              decoration: const InputDecoration(
                labelText: 'How did you feel?',
                border: OutlineInputBorder(),
              ),
              items: _moods.map((mood) {
                return DropdownMenuItem(
                  value: mood,
                  child: Text(mood),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _mood = value);
                }
              },
            ),

            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Memory date'),
                subtitle: Text(
                  '${_date.day}/${_date.month}/${_date.year}',
                ),
                onTap: _pickDate,
              ),
            ),

            const SizedBox(height: 16),
            _field(
              _description,
              'Describe your experience',
              maxLines: 6,
            ),

            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: const Text('Save Memory'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _field(
      TextEditingController controller,
      String label, {
        int maxLines = 1,
      }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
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
