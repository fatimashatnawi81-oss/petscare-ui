import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/care_task_provider.dart';
import '../../pets/providers/pet_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/translations.dart';

class CareTasksScreen extends StatefulWidget {
  const CareTasksScreen({super.key});

  @override
  State<CareTasksScreen> createState() => _CareTasksScreenState();
}

class _CareTasksScreenState extends State<CareTasksScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<CareTaskProvider>(context, listen: false).fetchTasks();
      Provider.of<PetProvider>(context, listen: false).fetchPets();
    });
  }

  void _showAddTaskSheet() {
    final petProvider = Provider.of<PetProvider>(context, listen: false);
    if (petProvider.pets.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('أضف حيواناً أولاً من صفحة حيواناتي!'),
            backgroundColor: Colors.orange),
      );
      return;
    }

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => const AddTaskBottomSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('المهام اليومية',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: AppTheme.primaryColor),
            onPressed: () =>
                Provider.of<CareTaskProvider>(context, listen: false)
                    .fetchTasks(),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Consumer<CareTaskProvider>(
            builder: (context, taskProvider, child) {
              if (taskProvider.isLoading) {
                return const Center(
                    child: CircularProgressIndicator(
                        color: AppTheme.primaryColor));
              }

              final pendingTasks = taskProvider.tasks
                  .where((t) => t.status == 'pending' || t.status == 'overdue')
                  .toList();
              final doneTasks =
                  taskProvider.tasks.where((t) => t.status == 'done').toList();

              if (taskProvider.tasks.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.task_alt, size: 80, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('لا توجد مهام حالياً.',
                          style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey)),
                      Text('اضغط على زر + لإضافة مهمة جديدة لصديقك.',
                          style: TextStyle(color: Colors.grey)),
                    ],
                  ),
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        _buildStatCard('قيد الانتظار',
                            pendingTasks.length.toString(), Colors.orange),
                        const SizedBox(width: 16),
                        _buildStatCard('مكتملة', doneTasks.length.toString(),
                            Colors.green),
                      ],
                    ),
                    const SizedBox(height: 32),
                    if (pendingTasks.isNotEmpty) ...[
                      const Text('مهام تحتاج إنجاز',
                          style: TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 16),
                      ...pendingTasks
                          .map((task) => _buildTaskCard(task, taskProvider)),
                      const SizedBox(height: 32),
                    ],
                    if (doneTasks.isNotEmpty) ...[
                      const Text('مهام مكتملة',
                          style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey)),
                      const SizedBox(height: 16),
                      ...doneTasks
                          .map((task) => _buildTaskCard(task, taskProvider)),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),

      // رجعنا الزر الأصلي تبع الإضافة
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddTaskSheet,
        backgroundColor: AppTheme.primaryColor,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10)
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 28, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(color: Colors.grey[600], fontSize: 14)),
          ],
        ),
      ),
    );
  }

  Widget _buildTaskCard(dynamic task, CareTaskProvider provider) {
    final isDone = task.status == 'done';
    final isOverdue = task.status == 'overdue';

    final timeStr = DateFormat('hh:mm a').format(task.dueAt.toLocal());
    final dateStr = DateFormat('yyyy-MM-dd').format(task.dueAt.toLocal());

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: isDone ? Colors.grey.shade50 : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: isOverdue
            ? Border.all(color: Colors.red.shade200, width: 1.5)
            : null,
        boxShadow: isDone
            ? []
            : [
                BoxShadow(
                    color: Colors.black.withOpacity(0.03),
                    blurRadius: 10,
                    offset: const Offset(0, 4))
              ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDone
                ? Colors.grey.shade200
                : AppTheme.primaryColor.withOpacity(0.1),
            shape: BoxShape.circle,
          ),
          child: Icon(
            _getCategoryIcon(task.category),
            color: isDone ? Colors.grey : AppTheme.primaryColor,
          ),
        ),
        title: Text(
          task.title,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            decoration: isDone ? TextDecoration.lineThrough : null,
            color: isDone ? Colors.grey : AppTheme.textDark,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 8.0),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 12,
            runSpacing: 4,
            children: [
              if (task.petName != null)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.pets, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(task.petName, style: const TextStyle(fontSize: 13)),
                  ],
                ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.access_time, size: 14, color: Colors.grey),
                  const SizedBox(width: 4),
                  Text('$dateStr | $timeStr',
                      style: TextStyle(
                          fontSize: 13,
                          color: isOverdue ? Colors.red : Colors.grey)),
                ],
              ),
            ],
          ),
        ),
        trailing: isDone
            ? const Icon(Icons.check_circle, color: Colors.green, size: 30)
            : ElevatedButton(
                onPressed: () async {
                  final success =
                      await provider.completeTask(task.id, task.occurrence);
                  if (success && mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                          content: Text('أحسنت! تم إنجاز المهمة 🎉'),
                          backgroundColor: Colors.green),
                    );
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.secondaryColor,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12)),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  elevation: 0,
                ),
                child: const Text('تم',
                    style: TextStyle(fontWeight: FontWeight.bold)),
              ),
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'water':
        return Icons.water_drop;
      case 'food':
      case 'feeding':
        return Icons.restaurant;
      case 'walk':
        return Icons.directions_walk;
      case 'medicine':
      case 'medication':
        return Icons.medical_services;
      case 'grooming':
        return Icons.content_cut;
      default:
        return Icons.task_alt;
    }
  }
}

// ==========================================
// شاشة إضافة المهمة (Bottom Sheet)
// ==========================================
class AddTaskBottomSheet extends StatefulWidget {
  const AddTaskBottomSheet({super.key});

  @override
  State<AddTaskBottomSheet> createState() => _AddTaskBottomSheetState();
}

class _AddTaskBottomSheetState extends State<AddTaskBottomSheet> {
  final _titleController = TextEditingController();
  String? _selectedPetId;
  String _selectedCategory = 'feeding';
  DateTime _dueDate = DateTime.now().add(const Duration(hours: 2));
  bool _isLoading = false;

  Future<void> _submit() async {
    if (_titleController.text.isEmpty || _selectedPetId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('يرجى إدخال اسم المهمة واختيار الحيوان'),
            backgroundColor: Colors.red),
      );
      return;
    }

    setState(() => _isLoading = true);

    final formattedDate = _dueDate.toUtc().toIso8601String();

    final taskData = {
      "petId": _selectedPetId,
      "title": _titleController.text.trim(),
      "category": _selectedCategory,
      "dueAt": formattedDate,
      "frequency": "once",
      "timeZone": "Asia/Amman"
    };

    final errorMsg = await Provider.of<CareTaskProvider>(context, listen: false)
        .addTask(taskData);

    if (errorMsg == null && mounted) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('تمت إضافة المهمة بنجاح! 🎯'),
            backgroundColor: Colors.green),
      );
    } else if (mounted) {
      setState(() => _isLoading = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(errorMsg!),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 4)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final petProvider = Provider.of<PetProvider>(context);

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
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text('إضافة مهمة جديدة',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
          const SizedBox(height: 24),
          TextField(
            controller: _titleController,
            decoration: const InputDecoration(
              labelText: 'اسم المهمة (مثال: إطعام القطة)',
              prefixIcon: Icon(Icons.title),
            ),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            decoration: const InputDecoration(
                labelText: 'الحيوان', prefixIcon: Icon(Icons.pets)),
            items: petProvider.pets.map((pet) {
              return DropdownMenuItem(
                  value: pet.id,
                  child: Text('${pet.name} (${translatePetType(pet.type)})'));
            }).toList(),
            onChanged: (val) => setState(() => _selectedPetId = val),
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            value: _selectedCategory,
            decoration: const InputDecoration(
                labelText: 'نوع المهمة', prefixIcon: Icon(Icons.category)),
            items: const [
              DropdownMenuItem(value: 'feeding', child: Text('إطعام / شرب')),
              DropdownMenuItem(value: 'walk', child: Text('تمشية')),
              DropdownMenuItem(
                  value: 'medication', child: Text('دواء / تطعيم')),
              DropdownMenuItem(value: 'grooming', child: Text('تنظيف / عناية')),
            ],
            onChanged: (val) => setState(() => _selectedCategory = val!),
          ),
          const SizedBox(height: 16),
          InkWell(
            onTap: () async {
              final date = await showDatePicker(
                  context: context,
                  initialDate: _dueDate,
                  firstDate: DateTime.now(),
                  lastDate: DateTime.now().add(const Duration(days: 365)));
              if (date != null) {
                final time = await showTimePicker(
                    context: context,
                    initialTime: TimeOfDay.fromDateTime(_dueDate));
                if (time != null) {
                  setState(() => _dueDate = DateTime(
                      date.year, date.month, date.day, time.hour, time.minute));
                }
              }
            },
            child: InputDecorator(
              decoration: const InputDecoration(
                  labelText: 'وقت التنفيذ',
                  prefixIcon: Icon(Icons.access_time)),
              child: Text(DateFormat('yyyy-MM-dd | hh:mm a').format(_dueDate)),
            ),
          ),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: _isLoading ? null : _submit,
            child: _isLoading
                ? const CircularProgressIndicator(color: Colors.white)
                : const Text('حفظ المهمة'),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
