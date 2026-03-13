import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../theme/app_theme.dart';
import '../widgets/widgets.dart';

class InquiryScreen extends StatefulWidget {
  const InquiryScreen({super.key});
  @override State<InquiryScreen> createState() => _InquiryScreenState();
}

class _InquiryScreenState extends State<InquiryScreen> {
  final _form    = GlobalKey<FormState>();
  final _name    = TextEditingController();
  final _email   = TextEditingController();
  final _phone   = TextEditingController();
  final _message = TextEditingController();
  bool _loading = false, _sent = false;

  @override void dispose() { _name.dispose(); _email.dispose(); _phone.dispose(); _message.dispose(); super.dispose(); }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await ApiService.submitInquiry(
        fullName: _name.text.trim(), email: _email.text.trim(),
        phone: _phone.text.trim(), message: _message.text.trim(),
      );
      if (mounted) setState(() => _sent = true);
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed: $e'), backgroundColor: AppColors.error));
    }
    if (mounted) setState(() => _loading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inquire')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: _sent ? _successView() : _formView(),
      ),
    );
  }

  Widget _formView() => Form(key: _form, child: Column(
    crossAxisAlignment: CrossAxisAlignment.start, children: [
      const Text('Get In Touch', style: TextStyle(color: Colors.white,
          fontWeight: FontWeight.bold, fontSize: 22)),
      const SizedBox(height: 6),
      const Text('We\'d love to hear from you. Fill the form and we\'ll respond within 24 hours.',
        style: TextStyle(color: AppColors.textMedium, fontSize: 13, height: 1.5)),
      const SizedBox(height: 24),
      _tf(_name,    'Full Name *',       required: true),
      _tf(_email,   'Email Address *',   required: true, type: TextInputType.emailAddress),
      _tf(_phone,   'Phone Number',      type: TextInputType.phone),
      TextFormField(
        controller: _message, maxLines: 5,
        decoration: const InputDecoration(labelText: 'Message *', alignLabelWithHint: true),
        validator: (v) => (v == null || v.trim().isEmpty) ? 'Message is required' : null,
      ),
      const SizedBox(height: 24),
      LoadingButton(isLoading: _loading, label: 'SEND MESSAGE', onPressed: _submit),
    ],
  ));

  Widget _successView() => Center(child: Padding(
    padding: const EdgeInsets.all(24),
    child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
      Container(width: 80, height: 80, decoration: const BoxDecoration(
        color: AppColors.success, shape: BoxShape.circle),
        child: const Icon(Icons.check, color: Colors.white, size: 40)),
      const SizedBox(height: 20),
      const Text('Message Sent!', style: TextStyle(color: Colors.white,
          fontWeight: FontWeight.bold, fontSize: 24)),
      const SizedBox(height: 10),
      const Text('Thank you for reaching out. We will get back to you within 24 hours.',
        textAlign: TextAlign.center,
        style: TextStyle(color: AppColors.textMedium, fontSize: 14, height: 1.6)),
      const SizedBox(height: 30),
      ElevatedButton(
        onPressed: () => setState(() { _sent = false; _name.clear(); _email.clear(); _phone.clear(); _message.clear(); }),
        child: const Text('Send Another Message'),
      ),
    ]),
  ));

  Widget _tf(TextEditingController ctrl, String label,
      {bool required = false, TextInputType? type}) =>
    Padding(padding: const EdgeInsets.only(bottom: 14), child: TextFormField(
      controller: ctrl, keyboardType: type,
      decoration: InputDecoration(labelText: label),
      validator: required ? (v) => (v == null || v.trim().isEmpty) ? '$label is required' : null : null,
    ));
}
