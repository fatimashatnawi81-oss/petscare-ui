import 'dart:async';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../auth/providers/auth_provider.dart';
import '../../pets/providers/pet_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/translations.dart';
import '../../game/screens/memory_game_screen.dart';
import '../../game/screens/catch_mouse_screen.dart';
import '../../game/screens/tic_tac_toe_screen.dart';
import '../../game/screens/flappy_pet_screen.dart';
import '../../game/screens/jumping_dog_screen.dart';
import '../../game/screens/snake_game_screen.dart';
import '../../game/screens/hungry_pet_screen.dart';

final List<Map<String, String>> hadiths = [
  {
    "text":
        "عَنْ أَبِي هُرَيْرَةَ -رَضِيَ اللَّهُ عَنْهُ- أَنَّ رَسُولَ اللَّهِ ﷺ قَالَ: «بَيْنَمَا رَجُلٌ يَمْشِي بِطَرِيقٍ اشْتَدَّ عَلَيْهِ الْعَطَشُ، فَوَجَدَ بِئْرًا فَنَزَلَ فِيهَا فَشَرِبَ وَخَرَجَ، فَإِذَا بِكَلْبٍ يَلْهَثُ، يَأْكُلُ الثَّرَى مِنَ الْعَطَشِ...» وَفِي رِوَايَةٍ: «فِي كُلِّ كَبِدٍ رَطْبَةٍ أَجْرٌ»",
    "source": "رواه البخاري ومسلم"
  },
  {
    "text":
        "عَنْ عَبْدِ اللَّهِ بْنِ عُمَرَ -رَضِيَ اللَّهُ عَنْهُمَا- أَنَّ رَسُولَ اللَّهِ ﷺ قَالَ: «دُخِلَتِ امْرَأَةٌ النَّارَ فِي هِرَّةٍ رَبَطَتْهَا، فَلَمْ تُطْعِمْهَا، وَلَمْ تَدَعْهَا تَأْكُلُ مِنْ خَشَاشِ الْأَرْضِ»",
    "source": "رواه البخاري ومسلم"
  },
  {
    "text":
        "عَنْ أَنَسِ بْنِ مَالِكٍ -رَضِيَ اللَّهُ عَنْهُ- قَالَ: كَانَ النَّبِيُّ ﷺ أَحْسَنَ النَّاسِ خُلُقًا، وَكَانَ لِي أَخٌ يُقَالُ لَهُ أَبُو عُمَيْرٍ... وَكَانَ إِذَا جَاءَ قَالَ: «يَا أَبَا عُمَيْرٍ مَا فَعَلَ النُّغَيْرُ؟!» نُغَرٌ كَانَ يَلْعَبُ بِهِ.",
    "source": "رواه البخاري ومسلم (النغير: طائر صغير)"
  },
  {
    "text":
        "عَنْ عَبْدِ الرَّحْمَنِ بْنِ عَبْدِ اللَّهِ عَنْ أَبِيهِ قَالَ: كُنَّا مَعَ رَسُولِ اللَّهِ ﷺ فِي سَفَرٍ... فَرَأَيْنَا حُمَرَةً مَعَهَا فَرْخَانِ، فَأَخَذْنَا فَرْخَيْهَا، فَجَاءَتِ الْحُمَرَةُ فَجَعَلَتْ تَفَرَّشُ، فَجَاءَ النَّبِيُّ ﷺ فَقَالَ: «مَنْ فَجَعَ هَذِهِ بِوَلَدِهَا؟! رُدُّوا وَلَدَهَا إِلَيْهَا»",
    "source": "رواه أبو داود"
  },
  {
    "text":
        "﴿وَمَا مِن دَابَّةٍ فِي الْأَرْضِ وَلَا طَائِرٍ يَطِيرُ بِجَنَاحَيْهِ إِلَّا أُمَمٌ أَمْثَالُكُمْ﴾",
    "source": "سورة الأنعام: 38"
  },
];

class HomeScreen extends StatefulWidget {
  final Function(int) onNavigate;

  const HomeScreen({super.key, required this.onNavigate});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PageController _pageController = PageController();
  Timer? _timer;
  int _currentHadithIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<PetProvider>(context, listen: false).fetchPets();
    });
    _startAutoPlay();
  }

  void _startAutoPlay() {
    _timer = Timer.periodic(const Duration(seconds: 7), (Timer timer) {
      if (_currentHadithIndex < hadiths.length - 1) {
        _currentHadithIndex++;
      } else {
        _currentHadithIndex = 0;
      }

      if (_pageController.hasClients) {
        _pageController.animateToPage(
          _currentHadithIndex,
          duration: const Duration(milliseconds: 800),
          curve: Curves.easeInOut,
        );
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('لوحة التحكم',
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout, color: Colors.red),
            onPressed: () {
              Provider.of<AuthProvider>(context, listen: false).logout();
              Navigator.pushReplacementNamed(context, '/login');
            },
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      colors: [AppTheme.primaryColor, Color(0xFF8E4A7E)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    boxShadow: [
                      BoxShadow(
                          color: AppTheme.primaryColor.withOpacity(0.3),
                          blurRadius: 20,
                          offset: const Offset(0, 10)),
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text('مرحباً بك مجدداً! 👋',
                                style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                            SizedBox(height: 12),
                            Text('كيف حال صديقك الصغير اليوم؟ دعنا نطمئن عليه.',
                                style: TextStyle(
                                    fontSize: 14, color: Colors.white70)),
                          ],
                        ),
                      ),
                      if (MediaQuery.of(context).size.width > 600)
                        const Icon(Icons.pets, size: 80, color: Colors.white24),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text('نظرة سريعة',
                        style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textDark)),
                    TextButton(
                      onPressed: () => widget.onNavigate(1),
                      child: const Text('عرض الكل',
                          style: TextStyle(color: AppTheme.primaryColor)),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SizedBox(
                  height: 90,
                  child: Consumer<PetProvider>(
                    builder: (context, petProvider, child) {
                      if (petProvider.isLoading) {
                        return const Center(
                            child: CircularProgressIndicator(
                                color: AppTheme.primaryColor));
                      }
                      if (petProvider.pets.isEmpty) {
                        return Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16)),
                          child: const Center(
                              child: Text(
                                  'لا يوجد حيوانات بعد. أضف صديقك الأول!',
                                  style: TextStyle(color: Colors.grey))),
                        );
                      }

                      return ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: petProvider.pets.length,
                        itemBuilder: (context, index) {
                          final pet = petProvider.pets[index];
                          return Container(
                            width: 200,
                            margin: const EdgeInsets.only(left: 12),
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 10)
                              ],
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      AppTheme.secondaryColor.withOpacity(0.2),
                                  child: const Icon(Icons.pets,
                                      color: AppTheme.secondaryColor),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(pet.name,
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16)),
                                      Text(translatePetType(pet.type),
                                          style: TextStyle(
                                              color: Colors.grey[600],
                                              fontSize: 12)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  height: 220,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(24),
                    gradient: const LinearGradient(
                      colors: [Color(0xFF1E3C72), Color(0xFF2A5298)],
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                    ),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 15,
                          offset: const Offset(0, 8))
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned(
                        left: -20,
                        bottom: -20,
                        child: Icon(Icons.format_quote,
                            size: 150, color: Colors.white.withOpacity(0.05)),
                      ),
                      PageView.builder(
                        controller: _pageController,
                        itemCount: hadiths.length,
                        onPageChanged: (index) {
                          setState(() {
                            _currentHadithIndex = index;
                          });
                        },
                        itemBuilder: (context, index) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 32.0, vertical: 24.0),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Expanded(
                                  child: SingleChildScrollView(
                                    child: Text(
                                      hadiths[index]["text"]!,
                                      textAlign: TextAlign.center,
                                      style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 18,
                                          height: 1.8,
                                          fontWeight: FontWeight.w600),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  hadiths[index]["source"]!,
                                  style: TextStyle(
                                      color: Colors.amber.shade300,
                                      fontSize: 14),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  decoration: BoxDecoration(
                    color: AppTheme.primaryColor.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: AppTheme.primaryColor.withOpacity(0.1)),
                  ),
                  child: const Text(
                    'فِي كُلِّ كَبِدٍ رَطْبَةٍ أَجْرٌ',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.primaryColor,
                        letterSpacing: 2.0),
                  ),
                ),
                const SizedBox(height: 32),
                const Text('الخدمات',
                    style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textDark)),
                const SizedBox(height: 16),
                GridView.builder(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount:
                        MediaQuery.of(context).size.width > 900 ? 4 : 2,
                    crossAxisSpacing: 16,
                    mainAxisSpacing: 16,
                    mainAxisExtent: 160,
                  ),
                  itemCount: 11, // <--- صارت 11 (4 أقسام + 7 ألعاب)
                  itemBuilder: (context, index) {
                    final services = [
                      {
                        'title': 'حيواناتي',
                        'subtitle': 'إدارة ملفات حيواناتك',
                        'icon': Icons.pets,
                        'color': AppTheme.primaryColor,
                        'index': 1
                      },
                      {
                        'title': 'المهام اليومية',
                        'subtitle': 'تتبع التطعيمات والطعام',
                        'icon': Icons.checklist,
                        'color': AppTheme.secondaryColor,
                        'index': 2
                      },
                      {
                        'title': 'السجل الصحي',
                        'subtitle': 'الزيارات الطبية',
                        'icon': Icons.medical_services,
                        'color': Colors.orange,
                        'index': 3
                      },
                      {
                        'title': 'الذكاء الاصطناعي',
                        'subtitle': 'خطط رعاية ذكية',
                        'icon': Icons.auto_awesome,
                        'color': Colors.purpleAccent,
                        'index': 4
                      },
                      {
                        'title': 'العب مع صديقك',
                        'subtitle': 'لعبة الذاكرة',
                        'icon': Icons.sports_esports,
                        'color': Colors.teal,
                        'index': 5
                      },
                      {
                        'title': 'اصطد الفأر',
                        'subtitle': 'لعبة سرعة',
                        'icon': Icons.pest_control_rodent,
                        'color': Colors.brown,
                        'index': 6
                      },
                      {
                        'title': 'الكلب ضد القطة',
                        'subtitle': 'لعبة إكس أو',
                        'icon': Icons.grid_3x3,
                        'color': Colors.indigo,
                        'index': 7
                      },
                      {
                        'title': 'القطة الطائرة',
                        'subtitle': 'تحدي الأنابيب',
                        'icon': Icons.flight_takeoff,
                        'color': Colors.cyan,
                        'index': 8
                      },
                      {
                        'title': 'الكلب الجريء',
                        'subtitle': 'نط فوق الصبار',
                        'icon': Icons.directions_run,
                        'color': Colors.deepOrange,
                        'index': 9
                      },
                      {
                        'title': 'الأفعى الجائعة',
                        'subtitle': 'كل التفاح واكبر',
                        'icon': Icons.linear_scale,
                        'color': Colors.green,
                        'index': 10
                      },
                      {
                        'title': 'الحيوان الجائع',
                        'subtitle': 'اسحب والتقط الأكل',
                        'icon': Icons.restaurant,
                        'color': Colors.pink,
                        'index': 11
                      },
                    ];
                    final srv = services[index];

                    // توجيه الألعاب للشاشات الخاصة بيها
                    if (srv['index'] == 5) {
                      return _buildFeatureCard(
                        srv['title'] as String,
                        srv['subtitle'] as String,
                        srv['icon'] as IconData,
                        srv['color'] as Color,
                        () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const MemoryGameScreen())),
                      );
                    } else if (srv['index'] == 6) {
                      return _buildFeatureCard(
                        srv['title'] as String,
                        srv['subtitle'] as String,
                        srv['icon'] as IconData,
                        srv['color'] as Color,
                        () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const CatchMouseScreen())),
                      );
                    } else if (srv['index'] == 7) {
                      return _buildFeatureCard(
                        srv['title'] as String,
                        srv['subtitle'] as String,
                        srv['icon'] as IconData,
                        srv['color'] as Color,
                        () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const TicTacToeScreen())),
                      );
                    } else if (srv['index'] == 8) {
                      return _buildFeatureCard(
                        srv['title'] as String,
                        srv['subtitle'] as String,
                        srv['icon'] as IconData,
                        srv['color'] as Color,
                        () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const FlappyPetScreen())),
                      );
                    } else if (srv['index'] == 9) {
                      return _buildFeatureCard(
                        srv['title'] as String,
                        srv['subtitle'] as String,
                        srv['icon'] as IconData,
                        srv['color'] as Color,
                        // ملاحظة: شلنا كلمة const من هنا عشان ما يطلع خطأ
                        () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => JumpingDogScreen())),
                      );
                    } else if (srv['index'] == 10) {
                      return _buildFeatureCard(
                        srv['title'] as String,
                        srv['subtitle'] as String,
                        srv['icon'] as IconData,
                        srv['color'] as Color,
                        // ملاحظة: شلنا كلمة const من هنا عشان ما يطلع خطأ
                        () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => SnakeGameScreen())),
                      );
                    } else if (srv['index'] == 11) {
                      return _buildFeatureCard(
                        srv['title'] as String,
                        srv['subtitle'] as String,
                        srv['icon'] as IconData,
                        srv['color'] as Color,
                        () => Navigator.push(
                            context,
                            MaterialPageRoute(
                                builder: (_) => const HungryPetScreen())),
                      );
                    }

                    // توجيه الأقسام الأساسية للتبويبات (Tabs)
                    return _buildFeatureCard(
                      srv['title'] as String,
                      srv['subtitle'] as String,
                      srv['icon'] as IconData,
                      srv['color'] as Color,
                      () => widget.onNavigate(srv['index'] as int),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard(String title, String subtitle, IconData icon,
      Color color, VoidCallback onTap) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      elevation: 0,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.grey.shade100, width: 1.5),
            boxShadow: [
              BoxShadow(
                  color: Colors.black.withOpacity(0.02),
                  blurRadius: 10,
                  offset: const Offset(0, 5))
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: color.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16)),
                child: Icon(icon, color: color, size: 28),
              ),
              const Spacer(),
              Text(title,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(subtitle,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}
