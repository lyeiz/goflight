import 'package:flutter/material.dart';
import '../state/app_state_scope.dart';

class ContactSupportFormPage extends StatefulWidget {
  const ContactSupportFormPage({super.key});

  @override
  State<ContactSupportFormPage> createState() => _ContactSupportFormPageState();
}

class _ContactSupportFormPageState extends State<ContactSupportFormPage> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _emailController;
  late TextEditingController _phoneController;
  late TextEditingController _subjectController;
  late TextEditingController _messageController;
  late TextEditingController _orderNumberController;

  String _selectedCategory = 'general';
  String _selectedPriority = 'normal';
  bool _isSubmitting = false;

  final List<Map<String, String>> _categories = [
    {'value': 'flight', 'label': '✈️ Masalah Penerbangan'},
    {'value': 'booking', 'label': '📋 Masalah Pemesanan'},
    {'value': 'payment', 'label': '💳 Masalah Pembayaran'},
    {'value': 'refund', 'label': '💰 Pembatalan & Refund'},
    {'value': 'eticket', 'label': '🎫 E-Ticket'},
    {'value': 'luggage', 'label': '🧳 Bagasi'},
    {'value': 'account', 'label': '👤 Akun & Profil'},
    {'value': 'technical', 'label': '🔧 Masalah Teknis'},
    {'value': 'general', 'label': '📞 Pertanyaan Umum'},
    {'value': 'complaint', 'label': '⚠️ Keluhan'},
    {'value': 'suggestion', 'label': '💡 Saran & Feedback'},
    {'value': 'other', 'label': '❓ Lainnya'},
  ];

  final List<Map<String, String>> _priorities = [
    {'value': 'low', 'label': 'Rendah - Tidak mendesak'},
    {'value': 'normal', 'label': 'Normal - Standar'},
    {'value': 'high', 'label': 'Tinggi - Perlu cepat'},
    {'value': 'urgent', 'label': 'Mendesak - Segera'},
  ];

  @override
  void initState() {
    super.initState();
    final appState = AppStateScope.of(context);
    _nameController = TextEditingController(text: appState.userName);
    _emailController = TextEditingController(text: appState.userEmail);
    _phoneController = TextEditingController();
    _subjectController = TextEditingController();
    _messageController = TextEditingController();
    _orderNumberController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    _orderNumberController.dispose();
    super.dispose();
  }

  void _submitForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isSubmitting = true);

    // Simulate API call
    await Future.delayed(const Duration(seconds: 2));

    if (!mounted) return;

    setState(() => _isSubmitting = false);

    // Show success dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text('✅ Berhasil Terkirim'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Terima kasih telah menghubungi kami!',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Nomor Tiket: #${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tim customer service kami akan menghubungi Anda dalam 2-4 jam ke email atau nomor telepon yang Anda berikan.',
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey[700],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              '📧 Email konfirmasi telah dikirim ke:',
              style: TextStyle(fontSize: 12),
            ),
            Text(
              _emailController.text,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _clearForm();
            },
            child: const Text('Tutup'),
          ),
        ],
      ),
    );
  }

  void _clearForm() {
    _nameController.clear();
    _phoneController.clear();
    _subjectController.clear();
    _messageController.clear();
    _orderNumberController.clear();
    _selectedCategory = 'general';
    _selectedPriority = 'normal';
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('📞 Hubungi Kami'),
        backgroundColor: Theme.of(context).primaryColor,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Info boxes
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info, color: Colors.blue[700]),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Kami siap melayani Anda 24/7. Respons dalam 2-4 jam.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.blue[900],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Contact Info Section
              _buildSectionTitle('📌 Kontak Langsung'),
              const SizedBox(height: 12),
              _buildContactInfo('📞 Telepon', '+62 21 1234 5678', () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Nomor telepon disalin')),
                );
              }),
              const SizedBox(height: 8),
              _buildContactInfo('📧 Email', 'support@goflight.com', () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Email disalin')),
                );
              }),
              const SizedBox(height: 8),
              _buildContactInfo('💬 WhatsApp', '+62 812 3456 7890', () {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Nomor WhatsApp disalin')),
                );
              }),
              const SizedBox(height: 24),

              // Form Section
              _buildSectionTitle('📝 Formulir Kontak'),
              const SizedBox(height: 12),

              // Name Field
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Nama Lengkap',
                  prefixIcon: const Icon(Icons.person),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Nama tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Email Field
              TextFormField(
                controller: _emailController,
                decoration: InputDecoration(
                  labelText: 'Email',
                  prefixIcon: const Icon(Icons.email),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Email tidak boleh kosong';
                  }
                  if (!value!.contains('@')) {
                    return 'Email tidak valid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Phone Field
              TextFormField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: 'Nomor Telepon',
                  prefixIcon: const Icon(Icons.phone),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Nomor telepon tidak boleh kosong';
                  }
                  if (value!.length < 10) {
                    return 'Nomor telepon minimal 10 digit';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Order Number Field
              TextFormField(
                controller: _orderNumberController,
                decoration: InputDecoration(
                  labelText: 'Nomor Pesanan (Opsional)',
                  hintText: 'Masukkan jika ada masalah dengan booking',
                  prefixIcon: const Icon(Icons.confirmation_number),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
              const SizedBox(height: 12),

              // Category Dropdown
              DropdownButtonFormField<String>(
                value: _selectedCategory,
                decoration: InputDecoration(
                  labelText: 'Kategori Pertanyaan',
                  prefixIcon: const Icon(Icons.category),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: _categories.map((cat) {
                  return DropdownMenuItem(
                    value: cat['value'],
                    child: Text(cat['label']!),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedCategory = value!);
                },
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Pilih kategori pertanyaan';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Priority Dropdown
              DropdownButtonFormField<String>(
                value: _selectedPriority,
                decoration: InputDecoration(
                  labelText: 'Tingkat Prioritas',
                  prefixIcon: const Icon(Icons.priority_high),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                items: _priorities.map((pri) {
                  return DropdownMenuItem(
                    value: pri['value'],
                    child: Text(pri['label']!),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() => _selectedPriority = value!);
                },
              ),
              const SizedBox(height: 12),

              // Subject Field
              TextFormField(
                controller: _subjectController,
                decoration: InputDecoration(
                  labelText: 'Subjek',
                  prefixIcon: const Icon(Icons.subject),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Subjek tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 12),

              // Message Field
              TextFormField(
                controller: _messageController,
                maxLines: 6,
                decoration: InputDecoration(
                  labelText: 'Pesan Anda',
                  hintText: 'Jelaskan masalah Anda secara detail...',
                  prefixIcon: const Icon(Icons.message),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  alignLabelWithHint: true,
                ),
                validator: (value) {
                  if (value?.isEmpty ?? true) {
                    return 'Pesan tidak boleh kosong';
                  }
                  if (value!.length < 20) {
                    return 'Pesan minimal 20 karakter';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),

              // Submit Button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submitForm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context).primaryColor,
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : const Text(
                          'Kirim Pesan',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
              const SizedBox(height: 12),

              // Clear Button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: _clearForm,
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  child: const Text('Bersihkan Form'),
                ),
              ),
              const SizedBox(height: 20),

              // FAQ Section
              _buildSectionTitle('❓ Pertanyaan Umum'),
              const SizedBox(height: 12),
              _buildFAQItem(
                'Berapa lama respons customer service?',
                'Kami merespons dalam 2-4 jam untuk pertanyaan normal, dan 30 menit untuk masalah mendesak.',
              ),
              const SizedBox(height: 8),
              _buildFAQItem(
                'Jam operasional customer service?',
                'Customer service kami tersedia 24/7 untuk membantu Anda kapan saja.',
              ),
              const SizedBox(height: 8),
              _buildFAQItem(
                'Apakah nomor pemesanan penting?',
                'Ya, nomor pemesanan membantu kami menemukan booking Anda dengan cepat dan memberikan solusi yang tepat.',
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
    );
  }

  Widget _buildContactInfo(String label, String value, VoidCallback onTap) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    value,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              Icon(
                Icons.content_copy,
                size: 18,
                color: Colors.grey[400],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFAQItem(String question, String answer) {
    return ExpansionTile(
      title: Text(
        question,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Text(
            answer,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
        ),
      ],
    );
  }
}
