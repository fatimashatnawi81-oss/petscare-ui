import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../pets/providers/pet_provider.dart';
import '../providers/health_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/translations.dart';
import '../../pets/models/pet_model.dart';

class HealthRecordsScreen extends StatefulWidget {
  const HealthRecordsScreen({super.key});

  @override
  State<HealthRecordsScreen> createState() => _HealthRecordsScreenState();
}

class _HealthRecordsScreenState extends State<HealthRecordsScreen> {
  String? _selectedPetId;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final petProvider = Provider.of<PetProvider>(context, listen: false);
      petProvider.fetchPets().then((_) {
        if (petProvider.pets.isNotEmpty) {
          setState(() => _selectedPetId = petProvider.pets.first.id);
          Provider.of<HealthProvider>(context, listen: false)
              .fetchRecords(_selectedPetId!);
        }
      });
    });
  }

  void _showAddRecordSheet() {
    if (_selectedPetId == null) return;
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddHealthRecordBottomSheet(petId: _selectedPetId!),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('السجل الصحي',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Column(
            children: [
              // 1. اختيار الحيوان
              Padding(
                padding: const EdgeInsets.all(24.0),
                child: Consumer<PetProvider>(
                  builder: (context, petProvider, child) {
                    if (petProvider.pets.isEmpty) {
                      return const Text(
                          'أضف حيواناً أولاً من صفحة حيواناتي لتتمكن من إضافة سجلات صحية.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.grey));
                    }
                    return DropdownButtonFormField<String>(
                      value: _selectedPetId,
                      decoration: const InputDecoration(
                        labelText: 'اختر الحيوان',
                        prefixIcon: Icon(Icons.pets),
                      ),
                      items: petProvider.pets.map((pet) {
                        return DropdownMenuItem(
                            value: pet.id,
                            child: Text(
                                '${pet.name} (${translatePetType(pet.type)})'));
                      }).toList(),
                      onChanged: (val) {
                        setState(() => _selectedPetId = val);
                        if (val != null) {
                          Provider.of<HealthProvider>(context, listen: false)
                              .fetchRecords(val);
                        }
                      },
                    );
                  },
                ),
              ),

              // 2. قائمة السجلات
              Expanded(
                child: Consumer<HealthProvider>(
                  builder: (context, healthProvider, child) {
                    if (healthProvider.isLoading) {
                      return const Center(
                          child: CircularProgressIndicator(
                              color: AppTheme.primaryColor));
                    }
                    if (healthProvider.errorMessage != null) {
                      return Center(
                          child: Text(healthProvider.errorMessage!,
                              style: const TextStyle(color: Colors.red)));
                    }
                    if (healthProvider.records.isEmpty) {
                      return const Center(
                          child: Text('لا توجد سجلات صحية لهذا الحيوان.',
                              style:
                                  TextStyle(color: Colors.grey, fontSize: 16)));
                    }

                    return ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: healthProvider.records.length,
                      itemBuilder: (context, index) {
                        final record = healthProvider.records[index];
                        return Card(
                          margin: const EdgeInsets.only(bottom: 16),
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                            side: BorderSide(color: Colors.grey.shade200),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.all(16.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      record.title,
                                      style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18),
                                    ),
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: AppTheme.secondaryColor
                                            .withOpacity(0.1),
                                        borderRadius: BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        translateHealthType(record.type),
                                        style: const TextStyle(
                                            color: AppTheme.secondaryColor,
                                            fontSize: 12,
                                            fontWeight: FontWeight.bold),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Wrap(
                                  spacing: 16,
                                  runSpacing: 8,
                                  children: [
                                    _buildIconText(
                                        Icons.calendar_today,
                                        DateFormat('yyyy-MM-dd')
                                            .format(record.occurredAt)),
                                    if (record.veterinarian != null)
                                      _buildIconText(Icons.local_hospital,
                                          record.veterinarian!),
                                    if (record.weightKg != null)
                                      _buildIconText(Icons.monitor_weight,
                                          '${record.weightKg} كغ'),
                                    if (record.nextDueAt != null)
                                      _buildIconText(Icons.event_repeat,
                                          'الموعد القادم: ${DateFormat('yyyy-MM-dd').format(record.nextDueAt!)}',
                                          color: Colors.orange),
                                  ],
                                ),
                                if (record.notes != null &&
                                    record.notes!.isNotEmpty) ...[
                                  const SizedBox(height: 12),
                                  Container(
                                    width: double.infinity,
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.shade50,
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Text(record.notes!,
                                        style: TextStyle(
                                            color: Colors.grey[700],
                                            fontSize: 13)),
                                  ),
                                ]
                              ],
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: _selectedPetId != null
          ? FloatingActionButton(
              onPressed: _showAddRecordSheet,
              backgroundColor: AppTheme.primaryColor,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : null,
    );
  }

  Widget _buildIconText(IconData icon, String text, {Color? color}) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: color ?? Colors.grey),
        const SizedBox(width: 4),
        Text(text,
            style: TextStyle(fontSize: 13, color: color ?? Colors.grey[600])),
      ],
    );
  }
}

// ==========================================
// شاشة إضافة سجل صحي (Bottom Sheet)
// ==========================================
class AddHealthRecordBottomSheet extends StatefulWidget {
  final String petId;
  const AddHealthRecordBottomSheet({super.key, required this.petId});

  @override
  State<AddHealthRecordBottomSheet> createState() =>
      _AddHealthRecordBottomSheetState();
}

class _AddHealthRecordBottomSheetState
    extends State<AddHealthRecordBottomSheet> {
  final _titleController = TextEditingController();
  final _vetController = TextEditingController();
  final _weightController = TextEditingController();
  final _notesController = TextEditingController();

  String _selectedType = 'vet_visit';
  DateTime _occurredAt = DateTime.now();
  DateTime? _nextDueAt;
  bool _isLoading = false;

  Future<void> _submit() async {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('أدخل عنوان السجل'), backgroundColor: Colors.red));
      return;
    }

    setState(() => _isLoading = true);

    // بناء الـ JSON بناءً على السواجر
    final data = {
      "type": _selectedType,
      "title": _titleController.text.trim(),
      "occurredAt": _occurredAt.toUtc().toIso8601String(),
      if (_vetController.text.isNotEmpty)
        "veterinarian": _vetController.text.trim(),
      if (_weightController.text.isNotEmpty)
        "weightKg": double.tryParse(_weightController.text),
      if (_notesController.text.isNotEmpty)
        "notes": _notesController.text.trim(),
      if (_nextDueAt != null)
        "nextDueAt": _nextDueAt!.toUtc().toIso8601String(),
    };

    final errorMsg = await Provider.of<HealthProvider>(context, listen: false)
        .addRecord(widget.petId, data);

    if (errorMsg == null && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('تمت إضافة السجل بنجاح! 🩺'),
          backgroundColor: Colors.green));
    } else if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg!), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
        left: 24,
        right: 24,
        top: 24,
      ),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('إضافة سجل صحي',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 24),
            DropdownButtonFormField<String>(
              value: _selectedType,
              decoration: const InputDecoration(
                  labelText: 'نوع السجل',
                  prefixIcon: Icon(Icons.medical_services)),
              items: const [
                DropdownMenuItem(value: 'vet_visit', child: Text('زيارة طبيب')),
                DropdownMenuItem(value: 'vaccination', child: Text('تطعيم')),
                DropdownMenuItem(value: 'medication', child: Text('دواء')),
                DropdownMenuItem(value: 'surgery', child: Text('عملية جراحية')),
                DropdownMenuItem(value: 'allergy', child: Text('حساسية')),
              ],
              onChanged: (val) => setState(() => _selectedType = val!),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                  labelText: 'العنوان (مثال: فحص دوري)',
                  prefixIcon: Icon(Icons.title)),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                          context: context,
                          initialDate: _occurredAt,
                          firstDate: DateTime(2000),
                          lastDate: DateTime.now());
                      if (date != null) setState(() => _occurredAt = date);
                    },
                    child: InputDecorator(
                      decoration: const InputDecoration(
                          labelText: 'تاريخ الحدوث',
                          prefixIcon: Icon(Icons.calendar_today)),
                      child: Text(DateFormat('yyyy-MM-dd').format(_occurredAt)),
                    ),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: InkWell(
                    onTap: () async {
                      final date = await showDatePicker(
                          context: context,
                          initialDate:
                              DateTime.now().add(const Duration(days: 7)),
                          firstDate: DateTime.now(),
                          lastDate: DateTime(2030));
                      if (date != null) setState(() => _nextDueAt = date);
                    },
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: 'الموعد القادم (اختياري)',
                        prefixIcon: const Icon(Icons.event_repeat),
                        suffixIcon: _nextDueAt != null
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 18),
                                onPressed: () =>
                                    setState(() => _nextDueAt = null))
                            : null,
                      ),
                      child: Text(_nextDueAt != null
                          ? DateFormat('yyyy-MM-dd').format(_nextDueAt!)
                          : 'غير محدد'),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _vetController,
                    decoration: const InputDecoration(
                        labelText: 'الطبيب البيطري (اختياري)',
                        prefixIcon: Icon(Icons.local_hospital)),
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: _weightController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                        labelText: 'الوزن (كغ)',
                        prefixIcon: Icon(Icons.monitor_weight)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'ملاحظات (اختياري)',
                  prefixIcon: Icon(Icons.notes),
                  alignLabelWithHint: true),
            ),
            const SizedBox(height: 32),
            ElevatedButton(
              onPressed: _isLoading ? null : _submit,
              child: _isLoading
                  ? const CircularProgressIndicator(color: Colors.white)
                  : const Text('حفظ السجل'),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
