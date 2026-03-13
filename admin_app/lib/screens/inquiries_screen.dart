import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/models.dart';
import '../services/admin_api.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class InquiriesScreen extends StatefulWidget {
  const InquiriesScreen({super.key});
  @override State<InquiriesScreen> createState() => _InquiriesScreenState();
}

class _InquiriesScreenState extends State<InquiriesScreen> {
  List<Inquiry> _inquiries = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    setState(() { _loading = true; _error = null; });
    try {
      _inquiries = await AdminApi.getInquiries();
    } catch (e) { _error = e.toString(); }
    finally { if (mounted) setState(() => _loading = false); }
  }

  Future<void> _delete(Inquiry inquiry) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('Delete Inquiry', style: TextStyle(color: Colors.white)),
        content: Text('Delete inquiry from ${inquiry.fullName}?',
            style: const TextStyle(color: Colors.white70)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel', style: TextStyle(color: Colors.white54))),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete')),
        ],
      ),
    );
    if (confirm != true) return;
    try {
      await AdminApi.deleteInquiry(inquiry.id);
      _load();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$e'), backgroundColor: AppColors.error));
    }
  }

  @override
  Widget build(BuildContext context) {
    final unread = _inquiries.where((i) => !i.isRead).length;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inquiries'),
        actions: [
          if (unread > 0)
            Padding(padding: const EdgeInsets.only(right: 16),
              child: Center(child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(color: Colors.blue, borderRadius: BorderRadius.circular(12)),
                child: Text('$unread unread', style: const TextStyle(
                    color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold)),
              ))),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Column(mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.error_outline, color: AppColors.error, size: 40),
                    const SizedBox(height: 10),
                    Text(_error!, style: const TextStyle(color: Colors.white54)),
                    const SizedBox(height: 14),
                    ElevatedButton(onPressed: _load, child: const Text('Retry')),
                  ]))
              : _inquiries.isEmpty
                  ? const EmptyState(
                      icon: Icons.inbox_outlined,
                      title: 'No inquiries yet',
                      subtitle: 'Customer messages will appear here.')
                  : RefreshIndicator(
                      onRefresh: _load,
                      child: ListView.builder(
                        padding: const EdgeInsets.all(14),
                        itemCount: _inquiries.length,
                        itemBuilder: (_, i) => _InquiryCard(
                          inquiry: _inquiries[i],
                          onMarkRead: () async {
                            await AdminApi.markRead(_inquiries[i].id);
                            _load();
                          },
                          onDelete: () => _delete(_inquiries[i]),
                        ),
                      ),
                    ),
    );
  }
}

class _InquiryCard extends StatelessWidget {
  final Inquiry inquiry;
  final VoidCallback onMarkRead;
  final VoidCallback onDelete;

  const _InquiryCard({
    required this.inquiry,
    required this.onMarkRead,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final fmt  = DateFormat('MMM d, yyyy – HH:mm');
    final read = inquiry.isRead;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: () => _showDetail(context),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [

            Row(children: [
              // Unread dot
              if (!read)
                Container(width: 8, height: 8, margin: const EdgeInsets.only(right: 8),
                  decoration: const BoxDecoration(
                      shape: BoxShape.circle, color: Colors.blue)),
              Expanded(child: Text(inquiry.fullName,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: read ? FontWeight.normal : FontWeight.bold,
                    fontSize: 15))),
              PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert, color: Colors.white38, size: 18),
                color: AppColors.surface,
                onSelected: (v) {
                  if (v == 'read') onMarkRead();
                  if (v == 'delete') onDelete();
                },
                itemBuilder: (_) => [
                  if (!inquiry.isRead)
                    const PopupMenuItem(value: 'read',
                        child: Row(children: [
                          Icon(Icons.mark_email_read_outlined, color: Colors.blue, size: 16),
                          SizedBox(width: 8),
                          Text('Mark as read', style: TextStyle(color: Colors.white)),
                        ])),
                  const PopupMenuItem(value: 'delete',
                      child: Row(children: [
                        Icon(Icons.delete_outline, color: AppColors.error, size: 16),
                        SizedBox(width: 8),
                        Text('Delete', style: TextStyle(color: AppColors.error)),
                      ])),
                ],
              ),
            ]),

            const SizedBox(height: 4),
            Row(children: [
              const Icon(Icons.email_outlined, color: AppColors.textMedium, size: 13),
              const SizedBox(width: 6),
              Text(inquiry.email,
                  style: const TextStyle(
                      color: AppColors.textMedium, fontSize: 12)),
              if (inquiry.phone != null) ...[
                const SizedBox(width: 12),
                const Icon(Icons.phone_outlined,
                    color: AppColors.textMedium, size: 13),
                const SizedBox(width: 4),
                Text(inquiry.phone!,
                    style: const TextStyle(
                        color: AppColors.textMedium, fontSize: 12)),
              ],
            ]),

            const SizedBox(height: 10),
            Text(inquiry.message,
                maxLines: 2, overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: read ? Colors.white54 : Colors.white70,
                    fontSize: 13, height: 1.5)),

            const SizedBox(height: 10),
            Row(children: [
              const Icon(Icons.access_time, color: Colors.white24, size: 12),
              const SizedBox(width: 4),
              Text(fmt.format(inquiry.createdAt),
                  style: const TextStyle(
                      color: Colors.white24, fontSize: 11)),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: read
                      ? Colors.white10
                      : Colors.blue.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(read ? 'Read' : 'Unread',
                    style: TextStyle(
                        color: read ? Colors.white38 : Colors.blue,
                        fontSize: 10, fontWeight: FontWeight.bold)),
              ),
            ]),
          ]),
        ),
      ),
    );
  }

  void _showDetail(BuildContext context) async {
    // Mark as read when opened
    if (!inquiry.isRead) onMarkRead();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => DraggableScrollableSheet(
        expand: false, initialChildSize: 0.75, maxChildSize: 0.95,
        builder: (_, ctrl) => SingleChildScrollView(
          controller: ctrl,
          padding: const EdgeInsets.all(24),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              const Icon(Icons.person_outline, color: AppColors.secondary, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(inquiry.fullName, style: const TextStyle(
                  color: Colors.white, fontWeight: FontWeight.bold, fontSize: 18))),
              IconButton(icon: const Icon(Icons.close, color: Colors.white54),
                  onPressed: () => Navigator.pop(context)),
            ]),
            const SizedBox(height: 4),
            Row(children: [
              const SizedBox(width: 30),
              Text(inquiry.email,
                  style: const TextStyle(color: AppColors.textMedium, fontSize: 13)),
              if (inquiry.phone != null) ...[
                const SizedBox(width: 12),
                Text(inquiry.phone!,
                    style: const TextStyle(color: AppColors.textMedium, fontSize: 13)),
              ],
            ]),

            const Divider(color: Colors.white10, height: 28),

            const Text('Message',
                style: TextStyle(color: AppColors.secondary,
                    fontWeight: FontWeight.bold, fontSize: 14)),
            const SizedBox(height: 10),
            Container(width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.white10),
              ),
              child: Text(inquiry.message,
                  style: const TextStyle(
                      color: Colors.white, fontSize: 15, height: 1.7)),
            ),

            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.delete_outline),
              label: const Text('Delete Inquiry'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.error,
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 48)),
              onPressed: () { Navigator.pop(context); onDelete(); },
            ),
          ]),
        ),
      ),
    );
  }
}
