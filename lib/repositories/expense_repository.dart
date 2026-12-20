import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/expense.dart';
import '../services/firestore_service.dart';

class ExpenseRepository {
  final FirestoreService _service;

  ExpenseRepository(this._service);

  Stream<QuerySnapshot<Map<String, dynamic>>> watchExpenses() {
    return _service.watch(FirestoreService.expenses);
  }

  Future<void> saveExpense(Expense expense) {
    return _service.save(
      FirestoreService.expenses,
      expense.id,
      expense.toMap(),
    );
  }

  Future<void> deleteExpense(String id) {
    return _service.delete(FirestoreService.expenses, id);
  }
}
