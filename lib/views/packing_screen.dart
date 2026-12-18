import 'package:material_ui/material_ui.dart';
import '../models/packing_item.dart';
import '../models/trip.dart';
import '../theme/app_theme.dart';
import '../widgets/packing_progress.dart';

class PackingScreen extends StatelessWidget {
  final Trip trip;
  final List<PackingItem> items;
  final Future<void> Function(PackingItem) onSave;
  final Future<void> Function(String) onDelete;

  const PackingScreen({
    super.key,
    required this.trip,
    required this.items,
    required this.onSave,
    required this.onDelete,
  });

  Future<void> _saveItem(
      BuildContext context,
      PackingItem item,
      ) async {
    try {
      await onSave(item);
    } catch (_) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to save item')),
      );
    }
  }

  Future<void> _openForm(
      BuildContext context, [
        PackingItem? item,
      ]) async {
    final result = await Navigator.push<PackingItem>(
      context,
      MaterialPageRoute(
        builder: (_) => PackingForm(trip: trip, item: item),
      ),
    );

    if (result != null && context.mounted) {
      await _saveItem(context, result);
    }
  }

  Future<void> _delete(
      BuildContext context,
      PackingItem item,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Packing Item?'),
        content: Text('Remove "${item.name}"?'),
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
        const SnackBar(content: Text('Unable to delete item')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final records = items
        .where((item) => item.tripId == trip.id)
        .toList()
      ..sort((a, b) {
        if (a.isPacked == b.isPacked) {
          return a.name.compareTo(b.name);
        }
        return a.isPacked ? 1 : -1;
      });

    final completed =
        records.where((item) => item.isPacked).length;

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

          const SizedBox(height: 16),
          PackingProgress(
            packedItems: completed,
            totalItems: records.length,
          ),

          const SizedBox(height: 24),
          const Text(
            'Packing Checklist',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          if (records.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Text('Your packing checklist is empty.'),
              ),
            ),

          ...records.map(
                (item) => Card(
              child: ListTile(
                leading: Checkbox(
                  value: item.isPacked,
                  activeColor: AppTheme.primary,
                  onChanged: (value) {
                    if (value == null) return;

                    _saveItem(
                      context,
                      PackingItem(
                        id: item.id,
                        tripId: item.tripId,
                        name: item.name,
                        category: item.category,
                        quantity: item.quantity,
                        isPacked: value,
                      ),
                    );
                  },
                ),

                title: Text(
                  item.name,
                  style: TextStyle(
                    decoration: item.isPacked
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                  ),
                ),

                subtitle: Text(
                  '${item.category} • Quantity: ${item.quantity}',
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
        label: const Text('Add Item'),
      ),
    );
  }
}

class PackingForm extends StatefulWidget {
  final Trip trip;
  final PackingItem? item;

  const PackingForm({
    super.key,
    required this.trip,
    this.item,
  });

  @override
  State<PackingForm> createState() => _PackingFormState();
}

class _PackingFormState extends State<PackingForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _name;
  late final TextEditingController _quantity;
  late String _category;

  final List<String> _categories = [
    'Clothing',
    'Documents',
    'Toiletries',
    'Electronics',
    'Health',
    'Other',
  ];

  @override
  void initState() {
    super.initState();

    _name = TextEditingController(
      text: widget.item?.name ?? '',
    );

    _quantity = TextEditingController(
      text: widget.item?.quantity.toString() ?? '1',
    );

    _category = widget.item?.category ?? 'Other';
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.pop(
      context,
      PackingItem(
        id: widget.item?.id ?? '',
        tripId: widget.trip.id,
        name: _name.text.trim(),
        category: _category,
        quantity: int.parse(_quantity.text.trim()),
        isPacked: widget.item?.isPacked ?? false,
      ),
    );
  }

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.item == null ? 'Add Item' : 'Edit Item',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _name,
              decoration: const InputDecoration(
                labelText: 'Item name',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter an item name';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                border: OutlineInputBorder(),
              ),
              items: _categories.map((category) {
                return DropdownMenuItem(
                  value: category,
                  child: Text(category),
                );
              }).toList(),
              onChanged: (value) {
                if (value != null) {
                  setState(() => _category = value);
                }
              },
            ),

            const SizedBox(height: 16),
            TextFormField(
              controller: _quantity,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Quantity',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final quantity =
                int.tryParse(value?.trim() ?? '');

                if (quantity == null || quantity <= 0) {
                  return 'Enter a positive whole number';
                }
                return null;
              },
            ),

            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: const Text('Save Item'),
            ),
          ],
        ),
      ),
    );
  }
}
