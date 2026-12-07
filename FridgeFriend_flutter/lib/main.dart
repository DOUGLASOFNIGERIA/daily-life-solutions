import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';

void main() {
  runApp(const FridgeFriendApp());
}

class FridgeFriendApp extends StatelessWidget {
  const FridgeFriendApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FridgeFriend',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E9B6F), brightness: Brightness.light),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF6FAF7),
      ),
      home: const HomePage(),
    );
  }
}

class FoodItem {
  String id;
  String name;
  String category;
  int quantity;
  DateTime expiry;
  bool used;

  FoodItem({required this.id, required this.name, required this.category, required this.quantity, required this.expiry, this.used = false});

  Map<String, dynamic> toJson() => {
    'id': id, 'name': name, 'category': category, 'quantity': quantity, 'expiry': expiry.toIso8601String(), 'used': used,
  };

  static FoodItem fromJson(Map<String, dynamic> j) => FoodItem(
    id: j['id'], name: j['name'], category: j['category'] ?? 'Other', quantity: j['quantity'] ?? 1,
    expiry: DateTime.parse(j['expiry']), used: j['used'] ?? false,
  );

  int get daysLeft => DateTime(expiry.year, expiry.month, expiry.day).difference(DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)).inDays;
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  List<FoodItem> items = [];
  String filter = 'All';
  final categories = ['All', 'Dairy', 'Vegetable', 'Fruit', 'Meat', 'Cooked', 'Other'];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('fridge_items');
    if (raw != null) {
      final list = (jsonDecode(raw) as List).map((e) => FoodItem.fromJson(e)).toList();
      setState(() { items = list; loading = false; });
    } else {
      setState(() {
        items = [
          FoodItem(id: '1', name: 'Milk', category: 'Dairy', quantity: 1, expiry: DateTime.now().add(const Duration(days: 2))),
          FoodItem(id: '2', name: 'Eggs', category: 'Dairy', quantity: 12, expiry: DateTime.now().add(const Duration(days: 10))),
          FoodItem(id: '3', name: 'Spinach', category: 'Vegetable', quantity: 1, expiry: DateTime.now().add(const Duration(days: 1))),
          FoodItem(id: '4', name: 'Cooked rice', category: 'Cooked', quantity: 1, expiry: DateTime.now().subtract(const Duration(days: 1))),
        ];
        loading = false;
      });
      _save();
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('fridge_items', jsonEncode(items.map((e) => e.toJson()).toList()));
  }

  List<FoodItem> get visible {
    var list = items.where((i) => !i.used).toList();
    if (filter != 'All') list = list.where((i) => i.category == filter).toList();
    list.sort((a,b) => a.expiry.compareTo(b.expiry));
    return list;
  }

  int get expiringSoon => items.where((i) => !i.used && i.daysLeft >= 0 && i.daysLeft <= 2).length;
  int get expired => items.where((i) => !i.used && i.daysLeft < 0).length;
  int get fresh => items.where((i) => !i.used && i.daysLeft > 2).length;

  Color statusColor(FoodItem i) {
    if (i.daysLeft < 0) return const Color(0xFFD9534F);
    if (i.daysLeft <= 2) return const Color(0xFFF0A500);
    return const Color(0xFF2E9B6F);
  }

  String statusText(FoodItem i) {
    if (i.daysLeft < 0) return 'Expired ${i.daysLeft.abs()}d ago';
    if (i.daysLeft == 0) return 'Expires today';
    if (i.daysLeft == 1) return '1 day left';
    return '${i.daysLeft} days left';
  }

  void _openAdd([FoodItem? existing]) {
    final nameC = TextEditingController(text: existing?.name ?? '');
    final qtyC = TextEditingController(text: (existing?.quantity ?? 1).toString());
    String cat = existing?.category ?? 'Other';
    DateTime expiry = existing?.expiry ?? DateTime.now().add(const Duration(days: 3));
    showModalBottomSheet(context: context, isScrollControlled: true, backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setM) => Padding(
        padding: EdgeInsets.only(left: 20, right: 20, top: 20, bottom: MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(existing == null ? 'Add food item' : 'Edit item', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
          const SizedBox(height: 14),
          TextField(controller: nameC, decoration: const InputDecoration(labelText: 'Food name', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          TextField(controller: qtyC, keyboardType: TextInputType.number, decoration: const InputDecoration(labelText: 'Quantity', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(value: cat, decoration: const InputDecoration(labelText: 'Category', border: OutlineInputBorder()),
            items: categories.where((c)=>c!='All').map((c)=>DropdownMenuItem(value:c, child: Text(c))).toList(),
            onChanged: (v)=> setM(()=>cat=v??'Other')),
          const SizedBox(height: 10),
          ListTile(contentPadding: EdgeInsets.zero, title: const Text('Expiry date'), subtitle: Text(DateFormat('EEE, MMM d, yyyy').format(expiry)),
            trailing: const Icon(Icons.calendar_today),
            onTap: () async {
              final picked = await showDatePicker(context: ctx, initialDate: expiry, firstDate: DateTime.now().subtract(const Duration(days: 365)), lastDate: DateTime.now().add(const Duration(days: 365*3)));
              if (picked != null) setM(()=>expiry=picked);
            }),
          const SizedBox(height: 10),
          SizedBox(width: double.infinity, child: FilledButton(
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14), backgroundColor: const Color(0xFF2E9B6F)),
            onPressed: () {
              if (nameC.text.trim().isEmpty) return;
              final item = FoodItem(id: existing?.id ?? DateTime.now().millisecondsSinceEpoch.toString(), name: nameC.text.trim(), category: cat, quantity: int.tryParse(qtyC.text) ?? 1, expiry: expiry, used: existing?.used ?? false);
              setState(() {
                if (existing == null) { items.add(item); } else { final idx = items.indexWhere((x)=>x.id==existing.id); if (idx!=-1) items[idx]=item; }
              });
              _save();
              Navigator.pop(ctx);
            },
            child: Text(existing == null ? 'Add item' : 'Save changes'),
          ))
        ])),
      )));
  }

  void _markUsed(FoodItem item) {
    setState(() { item.used = true; });
    _save();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${item.name} marked as used'), behavior: SnackBarBehavior.floating));
  }

  void _delete(FoodItem item) {
    setState(() { items.removeWhere((i)=>i.id==item.id); });
    _save();
  }

  @override
  Widget build(BuildContext context) {
    final list = visible;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: const Color(0xFFF6FAF7),
        title: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('FridgeFriend', style: TextStyle(fontWeight: FontWeight.w800, fontSize: 24)),
          Text('Waste less food, save more money.', style: TextStyle(fontSize: 12, color: Colors.black54)),
        ]),
        toolbarHeight: 72,
      ),
      floatingActionButton: FloatingActionButton.extended(onPressed: ()=>_openAdd(), backgroundColor: const Color(0xFF2E9B6F), foregroundColor: Colors.white, icon: const Icon(Icons.add), label: const Text('Add item')),
      body: loading ? const Center(child: CircularProgressIndicator()) : ListView(
        padding: const EdgeInsets.fromLTRB(16,8,16,100),
        children: [
          Row(children: [
            _StatCard(label: 'Fresh', value: '$fresh', color: const Color(0xFF2E9B6F)),
            const SizedBox(width: 10),
            _StatCard(label: 'Expiring soon', value: '$expiringSoon', color: const Color(0xFFF0A500)),
            const SizedBox(width: 10),
            _StatCard(label: 'Expired', value: '$expired', color: const Color(0xFFD9534F)),
          ]),
          const SizedBox(height: 14),
          SizedBox(height: 40, child: ListView(scrollDirection: Axis.horizontal, children: categories.map((c) {
            final sel = c == filter;
            return Padding(padding: const EdgeInsets.only(right: 8), child: ChoiceChip(label: Text(c), selected: sel, onSelected: (_)=>setState(()=>filter=c),
              selectedColor: const Color(0xFFDFF3E8), labelStyle: TextStyle(color: sel? const Color(0xFF1F6A4B): Colors.black87, fontWeight: FontWeight.w600)));
          }).toList())),
          const SizedBox(height: 14),
          if (list.isEmpty) Container(padding: const EdgeInsets.all(28), decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(18)),
            child: const Column(children: [Icon(Icons.kitchen_outlined, size: 48, color: Colors.black26), SizedBox(height: 10), Text('No items here', style: TextStyle(fontWeight: FontWeight.w700)), SizedBox(height: 4), Text('Add groceries to track expiry dates.', style: TextStyle(color: Colors.black54))])),
          ...list.map((item) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 8, offset: const Offset(0,2))]),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              leading: CircleAvatar(backgroundColor: statusColor(item).withOpacity(0.15), child: Icon(Icons.restaurant, color: statusColor(item))),
              title: Text(item.name, style: const TextStyle(fontWeight: FontWeight.w700)),
              subtitle: Text('${item.category} • Qty ${item.quantity}\n${DateFormat('MMM d').format(item.expiry)} • ${statusText(item)}'),
              isThreeLine: true,
              trailing: PopupMenuButton<String>(onSelected: (v){ if(v=='used') _markUsed(item); if(v=='edit') _openAdd(item); if(v=='delete') _delete(item); },
                itemBuilder: (_)=> const [
                  PopupMenuItem(value:'used', child: Text('Mark used')),
                  PopupMenuItem(value:'edit', child: Text('Edit')),
                  PopupMenuItem(value:'delete', child: Text('Delete')),
                ]),
            ),
          )),
          const SizedBox(height: 8),
          const Text('Tip: add items when you shop. Use "expiring soon" items first to cut waste.', style: TextStyle(color: Colors.black54, fontSize: 12), textAlign: TextAlign.center),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label; final String value; final Color color;
  const _StatCard({required this.label, required this.value, required this.color});
  @override
  Widget build(BuildContext context) {
    return Expanded(child: Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(16)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(value, style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800, color: color)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(fontSize: 12, color: Colors.black54)),
      ]),
    ));
  }
}
