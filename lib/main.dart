import 'package:flutter/material.dart';

// ============ 1. الموديلات ============
enum AccountType { asset, liability, equity, income, expense }

class Account {
  String id; String name; AccountType type;
  double debitTotal = 0; double creditTotal = 0;
  Account({required this.id, required this.name, required this.type});
  double get balance {
    if (type == AccountType.asset || type == AccountType.expense) return debitTotal - creditTotal;
    else return creditTotal - debitTotal;
  }
}

class JournalLine {
  String accountId; double debit = 0; double credit = 0;
  JournalLine({required this.accountId, this.debit = 0, this.credit = 0});
}

class JournalEntry {
  String id; DateTime date; String description; List<JournalLine> lines;
  JournalEntry({required this.id, required this.date, required this.description, required this.lines});
  double get totalDebit => lines.fold(0, (s, l) => s + l.debit);
  double get totalCredit => lines.fold(0, (s, l) => s + l.credit);
  bool get isBalanced => totalDebit == totalCredit;
}

class Invoice {
  String id; String customerName; double total; DateTime date; String type;
  Invoice({required this.id, required this.customerName, required this.total, required this.date, required this.type});
}

class DebtCustomer {
  String id; String name; String phone; double totalDebt = 0;
  DebtCustomer({required this.id, required this.name, required this.phone});
}

class Debt {
  String id; String customerId; double amount; double paid = 0; DateTime date; String note;
  Debt({required this.id, required this.customerId, required this.amount, required this.date, required this.note});
  double get remaining => amount - paid;
  bool get isPaid => remaining == 0;
}

class DebtPayment {
  String debtId; double amount; DateTime date;
  DebtPayment({required this.debtId, required this.amount, required this.date});
}

// ============ 2. الدفتر المركزي ============
class AppData {
  static List<Account> accounts = [
    Account(id: '1001', name: 'الصندوق', type: AccountType.asset),
    Account(id: '1002', name: 'البنك', type: AccountType.asset),
    Account(id: '1003', name: 'العملاء', type: AccountType.asset),
    Account(id: '1004', name: 'المخزون', type: AccountType.asset),
    Account(id: '2001', name: 'الموردين', type: AccountType.liability),
    Account(id: '3001', name: 'رأس المال', type: AccountType.equity),
    Account(id: '4001', name: 'المبيعات', type: AccountType.income),
    Account(id: '5001', name: 'المشتريات', type: AccountType.expense),
    Account(id: '5002', name: 'مصروف إيجار', type: AccountType.expense),
  ];
  static List<JournalEntry> entries = [];
  static List<Invoice> invoices = [];
  static List<DebtCustomer> debtCustomers = [];
  static List<Debt> debts = [];
  static List<DebtPayment> payments = [];

  static Account getAccount(String id) => accounts.firstWhere((a) => a.id == id);
  static double getBalance(String id) => getAccount(id).balance;

  static bool addEntry(String desc, List<JournalLine> lines) {
    var e = JournalEntry(id: 'JE-${entries.length + 1}', date: DateTime.now(), description: desc, lines: lines);
    if (!e.isBalanced || e.totalDebit <= 0) return false;
    entries.add(e);
    for (var l in lines) {
      var a = getAccount(l.accountId);
      a.debitTotal += l.debit;
      a.creditTotal += l.credit;
    }
    return true;
  }

  static void addSaleCash(String c, double t) {
    if (addEntry('بيع نقدي لـ $c', [JournalLine(accountId: '1001', debit: t), JournalLine(accountId: '4001', credit: t)])) {
      invoices.add(Invoice(id: 'INV-${invoices.length + 1}', customerName: c, total: t, date: DateTime.now(), type: 'sale'));
    }
  }

  static void addDebt(String name, String phone, double amount, String note) {
    var cust = debtCustomers.firstWhere((c) => c.name == name, orElse: () {
      var n = DebtCustomer(id: DateTime.now().millisecondsSinceEpoch.toString(), name: name, phone: phone);
      debtCustomers.add
