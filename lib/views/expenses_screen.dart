import 'package:material_ui/material_ui.dart';
import '../models/expense.dart';
import '../models/trip.dart';
import '../widgets/budget_summary.dart';

class ExpensesScreen extends StatelessWidget {
  final Trip trip;
  final List<Expense> expenses;
  final Future<void> Function(Expense) onSave;
  final Future<void> Function(String) onDelete;

  const ExpensesScreen({
    super.key,
    required this.trip,
    required this.expenses,
    required this.onSave,
    required this.onDelete,
  });

  Future<void> _openForm(
      BuildContext context, [
        Expense? expense,
      ]) async {
    final result = await Navigator.push<Expense>(
      context,
      MaterialPageRoute(
        builder: (_) => ExpenseForm(
          trip: trip,
          expense: expense,
        ),
      ),
    );

    if (result == null || !context.mounted) return;

    try {
      await onSave(result);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to save expense')),
      );
    }
  }

  Future<void> _delete(
      BuildContext context,
      Expense expense,
      ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Expense?'),
        content: Text('Remove "${expense.title}"?'),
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
      await onDelete(expense.id);
    } catch (_) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Unable to delete expense')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final records = expenses
        .where((expense) => expense.tripId == trip.id)
        .toList()
      ..sort((a, b) => b.date.compareTo(a.date));

    final spent = records.fold<double>(
      0,
          (total, expense) => total + expense.amount,
    );

    return Scaffold(
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(
            trip.destination,
            style: const TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 16),

          BudgetSummary(
            budget: trip.budget,
            spent: spent,
          ),

          const SizedBox(height: 24),
          const Text(
            'Expense History',
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),

          if (records.isEmpty)
            const Padding(
              padding: EdgeInsets.all(32),
              child: Center(
                child: Text('No expenses recorded yet.'),
              ),
            ),

          ...records.map(
                (expense) => Card(
              child: ListTile(
                leading: const CircleAvatar(
                  child: Icon(Icons.receipt_long),
                ),
                title: Text(expense.title),
                subtitle: Text(
                  '${expense.category}\n'
                      'LKR ${expense.amount.toStringAsFixed(2)}\n'
                      '${expense.date.day}/${expense.date.month}/'
                      '${expense.date.year}'
                      '${expense.notes.isEmpty ? '' : '\n${expense.notes}'}',
                ),
                trailing: PopupMenuButton<String>(
                  onSelected: (action) {
                    if (action == 'edit') {
                      _openForm(context, expense);
                    } else {
                      _delete(context, expense);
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
        label: const Text('Add Expense'),
      ),
    );
  }
}

class ExpenseForm extends StatefulWidget {
  final Trip trip;
  final Expense? expense;

  const ExpenseForm({
    super.key,
    required this.trip,
    this.expense,
  });

  @override
  State<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<ExpenseForm> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _title;
  late final TextEditingController _amount;
  late final TextEditingController _notes;

  late DateTime _date;
  late String _category;

  final List<String> _categories = [
    'Accommodation',
    'Transportation',
    'Food and Drink',
    'Activities',
    'Shopping',
    'Other',
  ];

  @override
  void initState() {
    super.initState();

    final expense = widget.expense;

    _title = TextEditingController(
      text: expense?.title ?? '',
    );
    _amount = TextEditingController(
      text: expense?.amount.toString() ?? '',
    );
    _notes = TextEditingController(
      text: expense?.notes ?? '',
    );

    _date = expense?.date ?? DateTime.now();
    _category = expense?.category ?? 'Other';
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
      Expense(
        id: widget.expense?.id ?? '',
        tripId: widget.trip.id,
        title: _title.text.trim(),
        category: _category,
        amount: double.parse(_amount.text.trim()),
        date: _date,
        notes: _notes.text.trim(),
      ),
    );
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.expense == null ? 'Add Expense' : 'Edit Expense',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _title,
              decoration: const InputDecoration(
                labelText: 'Expense title',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Enter an expense title';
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
              controller: _amount,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: const InputDecoration(
                labelText: 'Amount (LKR)',
                border: OutlineInputBorder(),
              ),
              validator: (value) {
                final amount =
                double.tryParse(value?.trim() ?? '');

                if (amount == null ||
                    !amount.isFinite ||
                    amount <= 0) {
                  return 'Enter an amount greater than zero';
                }
                return null;
              },
            ),

            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Expense date'),
                subtitle: Text(
                  '${_date.day}/${_date.month}/${_date.year}',
                ),
                onTap: _pickDate,
              ),
            ),

            const SizedBox(height: 16),
            TextFormField(
              controller: _notes,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                border: OutlineInputBorder(),
              ),
            ),

            const SizedBox(height: 24),
            FilledButton(
              onPressed: _save,
              child: const Text('Save Expense'),
            ),
          ],
        ),
      ),
    );
  }
}
