import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class OrderTrackingScreen extends StatefulWidget {
  const OrderTrackingScreen({super.key});
  @override State<OrderTrackingScreen> createState() => _OrderTrackingScreenState();
}

class _OrderTrackingScreenState extends State<OrderTrackingScreen> {
  final _emailCtrl   = TextEditingController();
  final _orderIdCtrl = TextEditingController();
  List<CustomOrder> _orders = [];
  bool _loading = false, _searched = false;
  String? _error;

  @override void dispose() { _emailCtrl.dispose(); _orderIdCtrl.dispose(); super.dispose(); }

  Future<void> _track() async {
    final email   = _emailCtrl.text.trim();
    final orderId = _orderIdCtrl.text.trim();
    if (email.isEmpty && orderId.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Enter your email or Order ID')));
      return;
    }
    setState(() { _loading = true; _error = null; _orders = []; });
    try {
      _orders = await ApiService.trackOrders(
          email: email.isNotEmpty ? email : null,
          orderId: orderId.isNotEmpty ? orderId : null);
      _searched = true;
    } catch (e) { _error = e.toString(); }
    finally { if (mounted) setState(() => _loading = false); }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Track My Order')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(18),
        child: Column(children: [
        // ── Search Card ──────────────────────────────────────────────────────
        Card(child: Padding(padding: const EdgeInsets.all(18), child: Column(children: [
          const Icon(Icons.search, color: AppColors.secondary, size: 40),
          const SizedBox(height: 8),
          const Text('Find Your Order', style: TextStyle(color: Colors.white,
              fontWeight: FontWeight.bold, fontSize: 17)),
          const SizedBox(height: 14),
          TextField(controller: _emailCtrl, keyboardType: TextInputType.emailAddress,
            decoration: const InputDecoration(labelText: 'Email Address',
              prefixIcon: Icon(Icons.email_outlined))),
          const Padding(padding: EdgeInsets.symmetric(vertical: 10),
            child: Row(children: [
              Expanded(child: Divider(color: Colors.white12)),
              Padding(padding: EdgeInsets.symmetric(horizontal: 10),
                child: Text('OR', style: TextStyle(color: Colors.white30, fontSize: 12))),
              Expanded(child: Divider(color: Colors.white12)),
            ])),
          TextField(controller: _orderIdCtrl,
            decoration: const InputDecoration(labelText: 'Order ID',
              prefixIcon: Icon(Icons.confirmation_number_outlined))),
          const SizedBox(height: 16),
          LoadingButton(isLoading: _loading, label: 'TRACK ORDER', onPressed: _track),
        ]))),

        const SizedBox(height: 20),

        // ── Results ──────────────────────────────────────────────────────────
        if (_error != null)
          Center(child: Column(children: [
            const Icon(Icons.error_outline, color: AppColors.error, size: 36),
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Colors.white54)),
          ]))
        else if (_searched && _orders.isEmpty)
          const Center(child: EmptyState(
            icon: Icons.inbox_outlined,
            title: 'No orders found',
            subtitle: 'Check your email address or Order ID and try again.'))
        else
          ..._orders.map((o) => _OrderCard(o)),
      ])),
    );
  }
}

class _OrderCard extends StatelessWidget {
  final CustomOrder order;
  const _OrderCard(this.order);

  static const _steps = ['Pending', 'Approved', 'In Progress', 'Completed'];

  int get _stepIndex {
    if (order.status == 'Rejected') return -1;
    return _steps.indexOf(order.status);
  }

  @override
  Widget build(BuildContext context) {
    final fmt = DateFormat('MMM d, yyyy');
    return Card(margin: const EdgeInsets.only(bottom: 16), child: Padding(
      padding: const EdgeInsets.all(18),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        // Header
        Row(children: [
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(order.customerName, style: const TextStyle(color: Colors.white,
                fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 2),
            Text('Submitted: ${fmt.format(order.dateSubmitted)}',
              style: const TextStyle(color: AppColors.textMedium, fontSize: 12)),
          ])),
          StatusBadge(order.status),
        ]),

        if (order.designTitle != null) ...[
          const SizedBox(height: 8),
          Row(children: [
            const Icon(Icons.design_services_outlined, color: AppColors.secondary, size: 16),
            const SizedBox(width: 6),
            Text(order.designTitle!,
              style: const TextStyle(color: AppColors.secondary, fontSize: 13)),
          ]),
        ],

        const SizedBox(height: 16),
        const Divider(color: Colors.white10),
        const SizedBox(height: 12),

        // Progress stepper
        if (order.status != 'Rejected') ...[
          Row(children: List.generate(_steps.length, (i) {
            final done    = i <= _stepIndex;
            final current = i == _stepIndex;
            return Expanded(child: Column(children: [
              Row(children: [
                if (i > 0) Expanded(child: Container(height: 2,
                  color: i <= _stepIndex ? AppColors.secondary : Colors.white12)),
                Container(width: 28, height: 28,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: done ? AppColors.secondary : Colors.white10,
                    border: current ? Border.all(color: AppColors.secondary, width: 2) : null,
                  ),
                  child: Icon(done ? Icons.check : Icons.circle, size: 14,
                    color: done ? Colors.black : Colors.white24)),
                if (i < _steps.length - 1) Expanded(child: Container(height: 2,
                  color: i < _stepIndex ? AppColors.secondary : Colors.white12)),
              ]),
              const SizedBox(height: 6),
              Text(_steps[i], textAlign: TextAlign.center,
                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600,
                  color: done ? AppColors.secondary : Colors.white30)),
            ]));
          })),
        ] else
          Container(padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.error.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.error.withOpacity(0.3))),
            child: const Row(children: [
              Icon(Icons.cancel_outlined, color: AppColors.error, size: 18),
              SizedBox(width: 8),
              Text('This order has been rejected',
                style: TextStyle(color: AppColors.error, fontSize: 13)),
            ])),

        // Admin response
        if (order.adminResponse != null && order.adminResponse!.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Divider(color: Colors.white10),
          const SizedBox(height: 10),
          const Text('Message from our team:',
            style: TextStyle(color: AppColors.textMedium, fontSize: 12)),
          const SizedBox(height: 6),
          Container(padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.secondary.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: AppColors.secondary.withOpacity(0.3))),
            child: Text(order.adminResponse!,
              style: const TextStyle(color: Colors.white, fontSize: 13, height: 1.5))),
        ],

        const SizedBox(height: 12),
        Text('Order ID: ${order.id}',
          style: const TextStyle(color: Colors.white24, fontSize: 11)),
      ]),
    ));
  }
}
