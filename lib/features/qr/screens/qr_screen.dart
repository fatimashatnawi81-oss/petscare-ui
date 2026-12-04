import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/qr_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../pets/models/pet_model.dart';

class QrScreen extends StatefulWidget {
  final Pet pet;
  const QrScreen({super.key, required this.pet});

  @override
  State<QrScreen> createState() => _QrScreenState();
}

class _QrScreenState extends State<QrScreen> {
  final _contactController = TextEditingController();
  bool _isEnabled = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<QrProvider>(context, listen: false)
          .fetchQrCode(widget.pet.id)
          .then((_) {
        final provider = Provider.of<QrProvider>(context, listen: false);
        if (provider.qrProfile != null) {
          setState(() => _isEnabled = true);
        }
      });
    });
  }

  void _activateQr() async {
    if (_contactController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('أدخل رقم هاتفك أو نص التواصل أولاً'),
            backgroundColor: Colors.orange),
      );
      return;
    }

    final errorMsg = await Provider.of<QrProvider>(context, listen: false)
        .enablePublicProfile(widget.pet.id, _contactController.text.trim());

    if (errorMsg == null && mounted) {
      setState(() => _isEnabled = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('تم تفعيل الملف العام بنجاح! 📱'),
            backgroundColor: Colors.green),
      );
    } else if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(errorMsg!), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text('الملف العام لـ ${widget.pet.name}',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 600),
          child: Consumer<QrProvider>(
            builder: (context, qrProvider, child) {
              if (qrProvider.isLoading) {
                return const Center(
                    child: CircularProgressIndicator(
                        color: AppTheme.primaryColor));
              }

              // 1. إذا كان غير مفعل
              if (!_isEnabled && qrProvider.qrProfile == null) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          shape: BoxShape.circle,
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.05),
                                blurRadius: 20)
                          ],
                        ),
                        child: const Icon(Icons.qr_code_2,
                            size: 80, color: AppTheme.primaryColor),
                      ),
                      const SizedBox(height: 32),
                      const Text('الملف العام غير مفعل',
                          style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.textDark)),
                      const SizedBox(height: 12),
                      const Text(
                        'عند تفعيل هذا الخيار، سيتم إنشاء رمز QR. إذا ضاع حيوانك، يمكن لأي شخص مسح الرمز ورؤية معلومات التواصل معك.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            color: Colors.grey, fontSize: 16, height: 1.5),
                      ),
                      const SizedBox(height: 32),
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                                color: Colors.black.withOpacity(0.03),
                                blurRadius: 15)
                          ],
                        ),
                        child: Column(
                          children: [
                            TextField(
                              controller: _contactController,
                              decoration: const InputDecoration(
                                labelText: 'نص التواصل (رقم هاتف أو إيميل)',
                                prefixIcon: Icon(Icons.phone),
                              ),
                            ),
                            const SizedBox(height: 24),
                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton(
                                onPressed: _activateQr,
                                child: const Text('تفعيل وإنشاء QR',
                                    style: TextStyle(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold)),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                );
              }

              // 2. إذا كان مفعل، بنعرض الصورة مع لوجو في النص
              if (qrProvider.qrProfile != null) {
                final base64String =
                    qrProvider.qrProfile!.qrDataUrl.split(',').last;
                final bytes = Uri.parse('data:image/png;base64,$base64String')
                    .data!
                    .contentAsBytes();

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    children: [
                      const Text(
                        'امسح هذا الرمز للوصول للملف العام',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark),
                      ),
                      const SizedBox(height: 32),

                      // حاوية الـ QR مع اللوجو
                      Container(
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30),
                          boxShadow: [
                            BoxShadow(
                                color: AppTheme.primaryColor.withOpacity(0.1),
                                blurRadius: 30,
                                offset: const Offset(0, 10))
                          ],
                          border:
                              Border.all(color: Colors.grey.shade100, width: 2),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // صورة الـ QR
                            ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child:
                                  Image.memory(bytes, width: 250, height: 250),
                            ),
                            // اللوجو في النص
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.black.withOpacity(0.1),
                                      blurRadius: 10)
                                ],
                              ),
                              child: const Icon(Icons.pets,
                                  color: AppTheme.primaryColor, size: 40),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),

                      // الرابط النصي
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.blue.shade50,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: SelectableText(
                          qrProvider.qrProfile!.url,
                          style: const TextStyle(
                              color: Colors.blue,
                              fontSize: 16,
                              fontWeight: FontWeight.w600),
                          textAlign: TextAlign.center,
                        ),
                      ),

                      const SizedBox(height: 16),
                      const Text(
                        'هذا الرابط يمكن مشاركته أيضاً للوصول للصفحة العامة.',
                        style: TextStyle(color: Colors.grey, fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }

              return const SizedBox();
            },
          ),
        ),
      ),
    );
  }
}
