import 'package:flutter/material.dart';
import '../services/admin_api.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';
import 'login_screen.dart';
import 'orders_screen.dart';
import 'inquiries_screen.dart';
import 'content_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});
  @override State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _totalOrders = 0, _pending = 0, _unreadInquiries = 0, _totalDesigns = 0;
  bool _loading = true;
  String? _adminName;

  @override void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() => _loading = true);
    try {
      final admin = await AdminApi.me();
      _adminName = admin?['username'] ?? 'Admin';

      final results = await Future.wait([
        AdminApi.getOrders(), AdminApi.getInquiries(), AdminApi.getDesigns(),
      ]);
      final orders    = results[0] as List;
      final inquiries = results[1] as List;
      final designs   = results[2] as List;

      _totalOrders     = orders.length;
      _pending         = orders.where((o) => o.status == 'Pending').length;
      _unreadInquiries = inquiries.where((i) => !i.isRead).length;
      _totalDesigns    = designs.length;
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _logout() async {
    await AdminApi.logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context,
      MaterialPageRoute(builder: (_) => const LoginScreen()), (r) => false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(icon: const Icon(Icons.logout), tooltip: 'Logout', onPressed: _logout),
        ],
      ),
      body: _loading
        ? const Center(child: CircularProgressIndicator())
        : RefreshIndicator(
            onRefresh: _load,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(18),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

                // Welcome
                Text('Welcome back,', style: const TextStyle(color: AppColors.textMedium, fontSize: 14)),
                Text(_adminName ?? 'Admin', style: const TextStyle(color: Colors.white,
                    fontWeight: FontWeight.bold, fontSize: 22)),
                const SizedBox(height: 22),

                // Stats grid
                GridView.count(
                  crossAxisCount: 2, shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 14, mainAxisSpacing: 14, childAspectRatio: 1.3,
                  children: [
                    StatCard(label:'Total Orders', value:'$_totalOrders',
                      icon:Icons.receipt_long_outlined, color:AppColors.secondary,
                      onTap: () => _go(const OrdersScreen())),
                    StatCard(label:'Pending Review', value:'$_pending',
                      icon:Icons.pending_outlined, color:Colors.orange,
                      onTap: () => _go(const OrdersScreen(initialFilter: 'Pending'))),
                    StatCard(label:'Unread Inquiries', value:'$_unreadInquiries',
                      icon:Icons.mark_email_unread_outlined, color:Colors.blue,
                      onTap: () => _go(const InquiriesScreen())),
                    StatCard(label:'Total Designs', value:'$_totalDesigns',
                      icon:Icons.design_services_outlined, color:Colors.purple,
                      onTap: () => _go(const ContentScreen())),
                  ],
                ),

                const SizedBox(height: 28),

                // Quick actions
                const Text('Manage', style: TextStyle(color: Colors.white,
                    fontWeight: FontWeight.bold, fontSize: 17)),
                const SizedBox(height: 14),
                _actionTile(Icons.design_services_outlined, 'Content Management',
                  'Upload and manage designs', AppColors.secondary,
                  () => _go(const ContentScreen())),
                _actionTile(Icons.receipt_long_outlined, 'Custom Orders',
                  'Review and update order status', Colors.orange,
                  () => _go(const OrdersScreen())),
                _actionTile(Icons.inbox_outlined, 'Customer Inquiries',
                  'Read and manage messages', Colors.blue,
                  () => _go(const InquiriesScreen())),
                _actionTile(Icons.lock_outline, 'Change Password',
                  'Update your admin password', Colors.grey,
                  () => _showChangePassword()),
              ]),
            ),
          ),
    );
  }

  void _go(Widget screen) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen))
        .then((_) => _load());
  }

  Widget _actionTile(IconData icon, String title, String subtitle, Color color, VoidCallback onTap) =>
    Card(margin: const EdgeInsets.only(bottom: 10), child: ListTile(
      onTap: onTap,
      leading: Container(width: 44, height: 44,
        decoration: BoxDecoration(color: color.withOpacity(0.15), borderRadius: BorderRadius.circular(10)),
        child: Icon(icon, color: color, size: 22)),
      title: Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Text(subtitle, style: const TextStyle(color: AppColors.textMedium, fontSize: 12)),
      trailing: const Icon(Icons.arrow_forward_ios, color: Colors.white24, size: 14),
    ));

  void _showChangePassword() {
    final _cur = TextEditingController();
    final _new = TextEditingController();
    bool saving = false;
    bool obscureCur = true;
    bool obscureNew = true;

    showDialog(context: context, builder: (ctx) => StatefulBuilder(
      builder: (ctx, setSt) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Change Password', style: TextStyle(color: Colors.white)),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(controller: _cur, obscureText: obscureCur,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'Current Password',
              suffixIcon: IconButton(
                icon: Icon(obscureCur ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: Colors.white54),
                onPressed: () => setSt(() => obscureCur = !obscureCur)),
            )),
          const SizedBox(height: 12),
          TextField(controller: _new, obscureText: obscureNew,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              labelText: 'New Password (min 8 chars)',
              suffixIcon: IconButton(
                icon: Icon(obscureNew ? Icons.visibility_outlined : Icons.visibility_off_outlined, color: Colors.white54),
                onPressed: () => setSt(() => obscureNew = !obscureNew)),
            )),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            onPressed: saving ? null : () async {
              setSt(() => saving = true);
              try {
                await AdminApi.changePassword(_cur.text, _new.text);
                if (ctx.mounted) { Navigator.pop(ctx);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                    content: Text('Password changed successfully'),
                    backgroundColor: AppColors.success)); }
              } catch (e) {
                if (ctx.mounted) ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('$e'), backgroundColor: AppColors.error));
              }
              setSt(() => saving = false);
            },
            child: saving ? const SizedBox(width:18,height:18,
                child:CircularProgressIndicator(color:Colors.black,strokeWidth:2))
              : const Text('Save')),
        ],
      ),
    ));
  }
}
