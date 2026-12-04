import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pet_provider.dart';
import '../models/pet_model.dart';
import '../../../core/theme/app_theme.dart';

class AddPetScreen extends StatefulWidget {
  final Pet? pet; 

  const AddPetScreen({super.key, this.pet});

  @override
  State<AddPetScreen> createState() => _AddPetScreenState();
}

class _AddPetScreenState extends State<AddPetScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _weightController = TextEditingController();
  String _selectedType = 'cat';

  @override
  void initState() {
    super.initState();
    if (widget.pet != null) {
      _nameController.text = widget.pet!.name;
      _weightController.text = widget.pet!.weightKg?.toString() ?? '';
      _selectedType = widget.pet!.type;
    }
  }

  void _submit() async {
    if (_formKey.currentState!.validate()) {
      final petData = {
        "name": _nameController.text.trim(),
        "type": _selectedType,
        "weightKg": double.tryParse(_weightController.text) ?? 0,
        "birthDate": widget.pet?.birthDate ?? "2024-01-01",
        "activityLevel": "medium"
      };

      final provider = Provider.of<PetProvider>(context, listen: false);
      String? errorMsg;

      if (widget.pet == null) {
        // إضافة جديدة
        errorMsg = await provider.addPet(petData);
      } else {
        // تعديل
        errorMsg = await provider.updatePet(widget.pet!.id, petData);
      }

      if (errorMsg == null && mounted) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(widget.pet == null
                  ? 'تمت إضافة الحيوان بنجاح! 🐾'
                  : 'تم تعديل البيانات بنجاح! ✏️'),
              backgroundColor: Colors.green),
        );
      } else if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(errorMsg!), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = context.watch<PetProvider>().isLoading;
    final isEditMode = widget.pet != null;

    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: Text(isEditMode ? 'تعديل بيانات الصديق' : 'إضافة صديق جديد',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: Container(
              padding: const EdgeInsets.all(32.0),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                boxShadow: [
                  BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 20,
                      offset: const Offset(0, 10)),
                ],
              ),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(isEditMode ? Icons.edit : Icons.pets,
                        size: 60, color: AppTheme.primaryColor),
                    const SizedBox(height: 20),
                    Text(
                      isEditMode
                          ? 'عدل بيانات صديقك'
                          : 'أضف تفاصيل صديقك الجديد',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textDark),
                    ),
                    const SizedBox(height: 32),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'اسم الحيوان',
                        prefixIcon: Icon(Icons.drive_file_rename_outline),
                      ),
                      validator: (v) => v!.isEmpty ? 'أدخل اسم الحيوان' : null,
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<String>(
                      value: _selectedType,
                      decoration: const InputDecoration(
                        labelText: 'النوع',
                        prefixIcon: Icon(Icons.category_outlined),
                      ),
                      items: const [
                        DropdownMenuItem(value: 'cat', child: Text('قطة')),
                        DropdownMenuItem(value: 'dog', child: Text('كلب')),
                        DropdownMenuItem(value: 'bird', child: Text('طائر')),
                      ],
                      onChanged: (val) => setState(() => _selectedType = val!),
                    ),
                    const SizedBox(height: 20),
                    TextFormField(
                      controller: _weightController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'الوزن (كغ)',
                        prefixIcon: Icon(Icons.monitor_weight_outlined),
                      ),
                    ),
                    const SizedBox(height: 32),
                    SizedBox(
                      height: 55,
                      child: ElevatedButton(
                        onPressed: isLoading ? null : _submit,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryColor,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16)),
                        ),
                        child: isLoading
                            ? const CircularProgressIndicator(
                                color: Colors.white)
                            : Text(isEditMode ? 'حفظ التعديلات' : 'حفظ الحيوان',
                                style: const TextStyle(
                                    fontSize: 18, fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
