import 'package:flutter/material.dart';
import 'app_data.dart';
import 'debt_page.dart';

void main() => runApp(DaftryApp());

class DaftryApp extends StatelessWidget {
  const DaftryApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        backgroundColor: Color(0xFFF6F8FB),
        appBar: AppBar(
          title: Text('دفتري'),
          backgroundColor: Color(0xFF1E4A7A),
          foregroundColor: Colors.white,
        ),
        body: Padding(
          padding: EdgeInsets.all(16),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(child: _card('الصندوق', '${AppData.getBalance('1001')} ريال', Icons.account_balance_wallet_outlined, Color(0xFF00C48C))),
                  SizedBox(width: 12),
                  Expanded(child: _card('المبيعات', '${AppData.getBalance('4001')} ريال', Icons.shopping_cart_outlined, Color(0xFF2D9CFF))),
                  SizedBox(width: 12),
                  Expanded(child: _card('الديون', '${AppData.totalDebts} ريال', Icons.people_outline, Colors.red)),
                ],
              ),
              SizedBox(height: 20),
              GestureDetector(
                onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => DebtPage())).then((_) => setState(() {})),
                child: Container(
                  width: double.infinity,
                  height: 90,
                  padding: EdgeInsets.all(16),
                  decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
                  child: Row(
                    children: [
                      CircleAvatar(backgroundColor: Color(0xFFFFE8E8), child: Icon(Icons.book_outlined, color: Colors.red)),
                      SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text('دفتر الدين', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                            Text('تابع ديون الزب
