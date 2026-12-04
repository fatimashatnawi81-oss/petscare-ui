import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/ai_provider.dart';
import '../../pets/providers/pet_provider.dart';
import '../../care_tasks/providers/care_task_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/translations.dart';

class AiScreen extends StatefulWidget {
  const AiScreen({super.key});

  @override
  State<AiScreen> createState() => _AiScreenState();
}

class _AiScreenState extends State<AiScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<AiProvider>(context, listen: false).fetchPlans();
      Provider.of<PetProvider>(context, listen: false).fetchPets();
    });
  }

  // دالة فتح شاشة توليد الخطة
  void _showGenerateDialog() {
    final petProvider = Provider.of<PetProvider>(context, listen: false);
    if (petProvider.pets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('أضف حيواناً أولاً لتتمكن من توليد خطة!'),
            backgroundColor: Colors.orange),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('توليد خطة رعاية ذكية'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
                'سيقوم الذكاء الاصطناعي بتحليل بيانات حيوانك واقتراح خطة رعاية مبدئية. هل توافق على مشاركة بيانات الحيوان؟'),
            const SizedBox(height: 16),
            DropdownButtonFormField<String>(
              decoration: const InputDecoration(labelText: 'اختر الحيوان'),
              items: petProvider.pets
                  .map((pet) => DropdownMenuItem(
                      value: pet.id,
                      child:
                          Text('${pet.name} (${translatePetType(pet.type)})')))
                  .toList(),
              onChanged: (val) {},
            )
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx), child: const Text('إلغاء')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final petId = petProvider.pets.first.id;
              final error =
                  await Provider.of<AiProvider>(context, listen: false)
                      .generatePlan(petId);
              if (error != null && mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(error), backgroundColor: Colors.red));
              }
            },
            child: const Text('توليد الآن'),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('خطط الرعاية الذكية',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Consumer<AiProvider>(
            builder: (context, aiProvider, child) {
              if (aiProvider.isLoading) {
                return const Center(
                    child: CircularProgressIndicator(
                        color: AppTheme.primaryColor));
              }

              if (aiProvider.plans.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.auto_awesome,
                          size: 80, color: Colors.grey),
                      const SizedBox(height: 16),
                      const Text('لا توجد خطط ذكية بعد.',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey)),
                      const SizedBox(height: 8),
                      const Text('دع الذكاء الاصطناعي يقترح لك خطة رعاية.',
                          style: TextStyle(color: Colors.grey)),
                      const SizedBox(height: 24),
                      ElevatedButton.icon(
                        onPressed: _showGenerateDialog,
                        icon: const Icon(Icons.auto_awesome),
                        label: const Text('توليد خطة جديدة'),
                      )
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(24),
                itemCount: aiProvider.plans.length,
                itemBuilder: (context, index) {
                  final plan = aiProvider.plans[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20)),
                    elevation: 0,
                    color: Colors.white,
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                'خطة ${DateFormat('yyyy-MM-dd').format(plan.createdAt)}',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold, fontSize: 18),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                  color: plan.status == 'approved'
                                      ? Colors.green.withOpacity(0.1)
                                      : Colors.orange.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  plan.status == 'approved'
                                      ? 'تمت الموافقة'
                                      : 'مسودة',
                                  style: TextStyle(
                                      color: plan.status == 'approved'
                                          ? Colors.green
                                          : Colors.orange,
                                      fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text('الاقتراحات:',
                              style: TextStyle(fontWeight: FontWeight.bold)),
                          ...plan.suggestions.map((s) => Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Row(
                                  children: [
                                    const Icon(Icons.check_circle_outline,
                                        size: 16,
                                        color: AppTheme.secondaryColor),
                                    const SizedBox(width: 8),
                                    Text(
                                        '${translateCategory(s['category'])} - الساعة ${s['time']}'),
                                  ],
                                ),
                              )),
                          const SizedBox(height: 20),
                          if (plan.status == 'draft')
                            SizedBox(
                              width: double.infinity,
                              child: ElevatedButton(
                                onPressed: () async {
                                  final error = await aiProvider.approvePlan(
                                      plan.id, plan.suggestions);
                                  if (error == null && mounted) {
                                    // تحديث المهام
                                    Provider.of<CareTaskProvider>(context,
                                            listen: false)
                                        .fetchTasks();
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                          content: Text(
                                              'تمت الموافقة! تفقد صفحة المهام.'),
                                          backgroundColor: Colors.green),
                                    );
                                  } else if (mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                        SnackBar(
                                            content: Text(error!),
                                            backgroundColor: Colors.red));
                                  }
                                },
                                child: const Text('موافقة وتحويل لمهام'),
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showGenerateDialog,
        backgroundColor: Colors.purpleAccent,
        icon: const Icon(Icons.auto_awesome, color: Colors.white),
        label: const Text('خطة جديدة',
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
      ),
    );
  }
}
