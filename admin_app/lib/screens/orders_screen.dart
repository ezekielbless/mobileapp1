import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../services/admin_api.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class OrdersScreen extends StatefulWidget {
  final String? initialFilter;
  const OrdersScreen({super.key, this.initialFilter});
  @override State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  List<CustomOrder> _orders = [];
  bool _loading = true;
  String? _filter;

  final _statuses = ['All','Pending','Approved','In Progress','Completed','Rejected'];

  @override
  void initState() { super.initState(); _filter = widget.initialFilter; _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try { _orders = await AdminApi.getOrders(status: _filter == 'All' ? null : _filter); }
    catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Custom Orders')),
      body: Column(children: [
        // Filter bar
        SizedBox(height: 52,
          child: ListView.builder(scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            itemCount: _statuses.length,
            itemBuilder: (_, i) {
              final s    = _statuses[i];
              final sel  = (_filter ?? 'All') == s;
              return Padding(padding: const EdgeInsets.only(right: 8),
                child: FilterChip(
                  label: Text(s),
                  selected: sel,
                  onSelected: (_) => setState(() { _filter = s == 'All' ? null : s; _load(); }),
                  selectedColor: AppColors.secondary,
                  backgroundColor: AppColors.surface,
                  labelStyle: TextStyle(color: sel ? Colors.black : Colors.white70,
                      fontWeight: FontWeight.w600, fontSize: 12),
                  side: const BorderSide(color: Colors.white12),
                ));
            })),

        Expanded(child: _loading
          ? const Center(child: CircularProgressIndicator())
          : _orders.isEmpty
            ? const Center(child: Text('No orders found',
                style: TextStyle(color: Colors.white54)))
            : RefreshIndicator(
                onRefresh: _load,
                child: ListView.builder(padding: const EdgeInsets.all(14),
                  itemCount: _orders.length,
                  itemBuilder: (_, i) => _OrderTile(_orders[i], onUpdated: _load)))),
      ]),
    );
  }
}

class _OrderTile extends StatelessWidget {
  final CustomOrder order;
  final VoidCallback onUpdated;
  const _OrderTile(this.order, {required this.onUpdated});

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('MMM d, yyyy');
    return Card(margin: const EdgeInsets.only(bottom: 12), child: Padding(
      padding: const EdgeInsets.all(16), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(order.customerName, style: const TextStyle(color: Colors.white,
                fontWeight: FontWeight.bold, fontSize: 15)),
            const SizedBox(height: 2),
            Text(order.email, style: const TextStyle(color: AppColors.textMedium, fontSize: 12)),
          ])),
          StatusBadge(order.status),
        ]),
        const SizedBox(height: 10),
        Wrap(spacing: 8, runSpacing: 6, children: [
          if (order.designTitle != null) _chip(Icons.design_services_outlined, order.designTitle!),
          if (order.size != null)        _chip(Icons.straighten, order.size!),
          if (order.selectedColor != null) _chip(Icons.palette_outlined, order.selectedColor!),
          if (order.fabricType != null)  _chip(Icons.texture, order.fabricType!),
        ]),
        const SizedBox(height: 10),
        Text('Submitted: ${fmt.format(order.dateSubmitted)}',
          style: const TextStyle(color: Colors.white24, fontSize: 11)),
        if (order.adminResponse != null && order.adminResponse!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Container(padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8)),
            child: Text(order.adminResponse!,
              style: const TextStyle(color: Colors.white70, fontSize: 12))),
        ],
        const SizedBox(height: 12),
        SizedBox(width: double.infinity,
          child: ElevatedButton.icon(
            icon: const Icon(Icons.edit_note, size: 18),
            label: const Text('Update Status'),
            onPressed: () => _showUpdate(context),
          )),
      ])));
  }

  Widget _chip(IconData icon, String label) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(color: AppColors.primary, borderRadius: BorderRadius.circular(6),
      border: Border.all(color: Colors.white10)),
    child: Row(mainAxisSize: MainAxisSize.min, children: [
      Icon(icon, size: 12, color: AppColors.textMedium),
      const SizedBox(width: 4),
      Text(label, style: const TextStyle(color: Colors.white70, fontSize: 11)),
    ]));

  void _showUpdate(BuildContext context) {
    String newStatus = order.status;
    final ctrl = TextEditingController(text: order.adminResponse);
    bool saving = false;

    showModalBottomSheet(context: context, isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => StatefulBuilder(builder: (ctx, setSt) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 20),
        child: SingleChildScrollView(
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Text('Update Order', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18)),
              const Spacer(),
              IconButton(icon: const Icon(Icons.close, color: Colors.white54), onPressed: () => Navigator.pop(ctx)),
            ]),
            Text('Customer: ${order.customerName}', style: const TextStyle(color: AppColors.textMedium, fontSize: 13)),
            const SizedBox(height: 18),
            DropdownButtonFormField<String>(
              value: newStatus,
              dropdownColor: AppColors.primary,
              decoration: const InputDecoration(labelText: 'New Status', isDense: true),
              items: ['Pending','Approved','In Progress','Completed','Rejected']
                .map((s) => DropdownMenuItem(value: s,
                  child: Row(children: [
                    Container(width: 10, height: 10, decoration: BoxDecoration(
                      shape: BoxShape.circle, color: AppColors.statusColor(s))),
                    const SizedBox(width: 8),
                    Text(s, style: const TextStyle(color: Colors.white)),
                  ]))).toList(),
              onChanged: (v) => setSt(() => newStatus = v!)),
            const SizedBox(height: 14),
            TextField(controller: ctrl, maxLines: 3, style: const TextStyle(color: Colors.white),
              decoration: const InputDecoration(
                labelText: 'Message to Customer (optional)', alignLabelWithHint: true, isDense: true)),
            const SizedBox(height: 16),
            SizedBox(width: double.infinity,
              child: ElevatedButton(
                onPressed: saving ? null : () async {
                  setSt(() => saving = true);
                  try {
                    await AdminApi.updateStatus(order.id, newStatus, ctrl.text.trim());
                    if (ctx.mounted) Navigator.pop(ctx);
                    onUpdated();
                  } catch (e) {
                    if (ctx.mounted) {
                      ScaffoldMessenger.of(ctx).showSnackBar(
                        SnackBar(content: Text('$e'), backgroundColor: AppColors.error));
                      setSt(() => saving = false);
                    }
                  }
                },
                child: saving
                  ? const SizedBox(width:22,height:22,child:CircularProgressIndicator(color:Colors.black,strokeWidth:2))
                  : const Text('SAVE CHANGES'))),
          ]),
        )))).whenComplete(() => ctrl.dispose());
  }
}
