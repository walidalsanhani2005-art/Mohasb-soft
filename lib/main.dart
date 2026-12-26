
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
      debtCustomers.add(n); return n;
    });
    debts.add(Debt(id: DateTime.now().millisecondsSinceEpoch.toString(), customerId: cust.id, amount: amount, date: DateTime.now(), note: note));
    cust.totalDebt += amount;
    addEntry('دين على $name - $note', [JournalLine(accountId: '1003', debit: amount), JournalLine(accountId: '4001', credit: amount)]);
  }

  static void payDebt(String name, double amount) {
    var cust = debtCustomers.firstWhere((c) => c.name == name);
    cust.totalDebt -= amount;
    var unpaid = debts.where((d) => d.customerId == cust.id && !d.isPaid).toList();
    double left = amount;
    for (var d in unpaid) {
      if (left <= 0) break;
      double p = d.remaining < left ? d.remaining : left;
      d.paid += p; left -= p;
      payments.add(DebtPayment(debtId: d.id, amount: p, date: DateTime.now()));
    }
    addEntry('سداد من $name', [JournalLine(accountId: '1001', debit: amount), JournalLine(accountId: '1003', credit: amount)]);
  }

  static double get totalDebts => debtCustomers.fold(0, (s, c) => s + c.totalDebt);
}

// ============ 3. التطبيق ============
void main() => runApp(DaftryApp());

class DaftryApp extends StatelessWidget {
  const DaftryApp({super.key});
  @override Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, home: HomePage());
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Color(0xFFF6F8FB),
        appBar: AppBar(title: Text('دفتري'), backgroundColor: Color(0xFF1E4A7A), foregroundColor: Colors.white),
        body: Padding(
          padding: EdgeInsets.all(16),
          child: Column(children: [
            Row(children: [
              Expanded(child: _card('الصندوق', '${AppData.getBalance('1001')} ريال', Icons.account_balance_wallet_outlined, Color(0xFF00C48C))),
              SizedBox(width: 12),
              Expanded(child: _card('المبيعات', '${AppData.getBalance('4001')} ريال', Icons.shopping_cart_outlined, Color(0xFF2D9CFF))),
              SizedBox(width: 12),
              Expanded(child: _card('الديون', '${AppData.totalDebts} ريال', Icons.people_outline, Colors.red)),
            ]),
            SizedBox(height: 20),
            GestureDetector(
              onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DebtPage())).then((_) => setState(() {})),
              child: Container(
                width: double.infinity, height: 90, padding: EdgeInsets.all(16),
                decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                child: Row(children: [
                  CircleAvatar(backgroundColor: Color(0xFFFFE8E8), child: Icon(Icons.book_outlined, color: Colors.red)),
                  SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                    Text('دفتر الدين', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                    Text('تابع ديون الزباين وسدادهم'),
                  ])),
                  Icon(Icons.arrow_back_ios, size: 16),
                ]),
              ),
            ),
            SizedBox(height: 12),
            ElevatedButton(
              onPressed: () { AppData.addSaleCash('زبون نقدي', 5000); setState(() {}); },
              style: ElevatedButton.styleFrom(backgroundColor: Color(0xFF1E4A7A), minimumSize: Size(double.infinity, 50)),
              child: Text('بيع سريع 5000 نقداً - جرب!', style: TextStyle(color: Colors.white)),
            ),
          ]),
        ),
      ),
    );
  }
  Widget _card(String title, String value, IconData icon, Color color) {
    return Container(
      height: 110, decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(icon, color: color, size: 32),
        SizedBox(height: 8),
        Text(title),
        Text(value, style: TextStyle(fontWeight: FontWeight.bold, color: color)),
      ]),
    );
  }
}

// ============ 4. صفحة دفتر الدين ============
class DebtPage extends StatefulWidget {
  const DebtPage({super.key});
  @override State<DebtPage> createState() => _DebtPageState();
}

class _DebtPageState extends State<DebtPage> {
  @override Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(title: Text('دفتر الدين'), backgroundColor: Color(0xFF1E4A7A), foregroundColor: Colors.white),
        body: Column(children: [
          Container(
            margin: EdgeInsets.all(16), padding: EdgeInsets.all(20),
            decoration: BoxDecoration(color: Color(0xFFFFE8E8), borderRadius: BorderRadius.circular(16)),
            child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
              Text('إجمالي الديون', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              Text('${AppData.totalDebts} ريال', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.red)),
            ]),
          ),
          Expanded(
            child: AppData.debtCustomers.isEmpty
                ? Center(child: Text('ما فيه ديون 🎉', style: TextStyle(fontSize: 20)))
                : ListView.builder(
                    itemCount: AppData.debtCustomers.length,
                    itemBuilder: (c, i) {
                      var cust = AppData.debtCustomers[i];
                      return Card(
                        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        child: ListTile(
                          leading: CircleAvatar(child: Text(cust.name[0])),
                          title: Text(cust.name, style: TextStyle(fontWeight: FontWeight.bold)),
                          subtitle: Text(cust.phone),
                          trailing: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                            Text('${cust.totalDebt} ريال', style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                            SizedBox(height: 4),
                            InkWell(
                              onTap: () => _showPayDialog(cust.name),
                              child: Container(padding: EdgeInsets.symmetric(horizontal: 12, vertical: 4), decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(8)), child: Text('سدد', style: TextStyle(color: Colors.white))),
                            ),
                          ]),
                        ),
                      );
                    },
                  ),
          ),
        ]),
        floatingActionButton: FloatingActionButton(backgroundColor: Color(0xFF1E4A7A), onPressed: _showAddDialog, child: Icon(Icons.add, color: Colors.white)),
      ),
    );
  }

  void _showAddDialog() {
    var nameC = TextEditingController(); var phoneC = TextEditingController(); var amountC = TextEditingController(); var noteC = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text('دين جديد'),
      content: Column(mainAxisSize: MainAxisSize.min, children: [
        TextField(controller: nameC, decoration: InputDecoration(labelText: 'اسم الزبون')),
        TextField(controller: phoneC, decoration: InputDecoration(labelText: 'رقم الجوال')),
        TextField(controller: amountC, decoration: InputDecoration(labelText: 'المبلغ'), keyboardType: TextInputType.number),
        TextField(controller: noteC, decoration: InputDecoration(labelText: 'وش أخذ؟')),
      ]),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('إلغاء')), ElevatedButton(onPressed: () {
        AppData.addDebt(nameC.text, phoneC.text, double.tryParse(amountC.text) ?? 0, noteC.text);
        Navigator.pop(context); setState(() {});
      }, child: Text('حفظ'))],
    ));
  }

  void _showPayDialog(String name) {
    var amountC = TextEditingController();
    showDialog(context: context, builder: (_) => AlertDialog(
      title: Text('سداد من $name'),
      content: TextField(controller: amountC, decoration: InputDecoration(labelText: 'كم دفع؟'), keyboardType: TextInputType.number),
      actions: [TextButton(onPressed: () => Navigator.pop(context), child: Text('إلغاء')), ElevatedButton(onPressed: () {
        AppData.payDebt(name, double.tryParse(amountC.text) ?? 0);
        Navigator.pop(context); setState(() {});
      }, child: Text('تأكيد السداد'))],
    ));
  }
}
