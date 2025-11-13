import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart' hide CalendarDatePicker;
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nepali_utils/nepali_utils.dart';
import 'package:nepali_date_picker/nepali_date_picker.dart' as picker;
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:flutter/painting.dart';
import 'dart:convert';
import 'package:url_launcher/url_launcher.dart';
import 'dart:async';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return ShadApp.cupertino(
      title: 'Maternal Health',
      home: const SplashScreen(),
      cupertinoThemeBuilder: (ctx, theme) {
        return theme.copyWith(applyThemeToAll: true);
      },
      materialThemeBuilder: (ctx, theme) {
        return theme.copyWith(
          appBarTheme: const AppBarTheme(toolbarHeight: 52),
        );
      },
      themeMode: ThemeMode.light,
    );
  }
}

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAndNavigate();
  }

  Future<void> _checkAndNavigate() async {
    final prefs = await SharedPreferences.getInstance();
    final hasAnsweredQuestions = prefs.getBool('hasAnsweredQuestions') ?? false;

    await Future.delayed(const Duration(seconds: 3));
    if (mounted) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder:
              (context) =>
                  hasAnsweredQuestions
                      ? const HomeScreen()
                      : const QuestionnaireScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              SvgPicture.asset('assets/logo.svg', width: 180, height: 180),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'Pregnancy',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: Colors.pink[400],
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'को',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: Colors.red[400],
                      letterSpacing: 0.5,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Sathi',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: Colors.blue[400],
                      letterSpacing: 0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 60),
              SizedBox(
                width: 48,
                height: 48,
                child: CircularProgressIndicator(
                  strokeWidth: 4,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.pink[300]!),
                ),
              ),
              const SizedBox(height: 60),
              Card(
                elevation: 4,
                margin: const EdgeInsets.symmetric(horizontal: 40),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 20,
                  ),
                  child: Text(
                    '"Pregnancy is the only time when you can carry your heart outside of your body."',
                    style: TextStyle(
                      fontSize: 18,
                      fontStyle: FontStyle.italic,
                      color: Colors.grey[800],
                      height: 1.5,
                      letterSpacing: 0.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class QuestionnaireScreen extends StatefulWidget {
  const QuestionnaireScreen({super.key});

  @override
  State<QuestionnaireScreen> createState() => _QuestionnaireScreenState();
}

class _QuestionnaireScreenState extends State<QuestionnaireScreen> {
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  final _ageController = TextEditingController();
  final _emergencyContactController = TextEditingController();
  NepaliDateTime? _selectedDate;
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    _ageController.dispose();
    _emergencyContactController.dispose();
    super.dispose();
  }

  Future<void> _pickContact() async {
    if (await FlutterContacts.requestPermission()) {
      try {
        final contact = await FlutterContacts.openExternalPick();
        if (contact != null) {
          final fullContact = await FlutterContacts.getContact(contact.id);
          if (fullContact?.phones.isNotEmpty ?? false) {
            setState(() {
              _emergencyContactController.text = fullContact!
                  .phones
                  .first
                  .number
                  .replaceAll(RegExp(r'[^\d]'), ''); // Keep only digits
            });
          }
        }
      } catch (e) {
        // debug error e by printing
        if (kDebugMode) {
          print(e);
        }

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Failed to pick contact')),
          );
        }
      }
    }
  }

  Future<void> _saveAnswers() async {
    if (_formKey.currentState?.validate() ?? false) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('hasAnsweredQuestions', true);
      await prefs.setString('weight', _weightController.text);
      await prefs.setString('height', _heightController.text);
      await prefs.setString('age', _ageController.text);
      await prefs.setString(
        'emergencyContact',
        _emergencyContactController.text,
      );
      await prefs.setString(
        'lastPeriod',
        _selectedDate?.toDateTime().toIso8601String() ?? '',
      );

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Initial Questions',
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
        child: Form(
          key: _formKey,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 600),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(Icons.security, color: Colors.blue[400]),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Text(
                              'All data is stored locally on your device and is only used for pregnancy tracking and emergency purposes.',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[800],
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    'Please answer these questions to help us personalize your experience',
                    style: TextStyle(
                      fontSize: 18,
                      height: 1.5,
                      color: Colors.grey[800],
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 40),

                  _buildQuestionSection(
                    'What is your age?',
                    ShadInputFormField(
                      controller: _ageController,
                      placeholder: const Text('Enter your age'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value.isEmpty) return 'Please enter your age';
                        final age = int.tryParse(value);
                        if (age == null || age < 15 || age > 60) {
                          return 'Please enter a valid age';
                        }
                        return null;
                      },
                    ),
                  ),

                  _buildQuestionSection(
                    'What is your height? (cm)',
                    ShadInputFormField(
                      controller: _heightController,
                      placeholder: const Text('Height in cm'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value.isEmpty) return 'Please enter your height';
                        final height = double.tryParse(value);
                        if (height == null || height < 100 || height > 250) {
                          return 'Please enter a valid height';
                        }
                        return null;
                      },
                    ),
                  ),

                  _buildQuestionSection(
                    'What is your current weight? (kg)',
                    ShadInputFormField(
                      controller: _weightController,
                      placeholder: const Text('Weight in kg'),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value.isEmpty) return 'Please enter your weight';
                        final weight = double.tryParse(value);
                        if (weight == null || weight < 20 || weight > 200) {
                          return 'Please enter a valid weight';
                        }
                        return null;
                      },
                    ),
                  ),

                  _buildQuestionSection(
                    'Emergency Contact Number',
                    Row(
                      children: [
                        Expanded(
                          child: ShadInputFormField(
                            controller: _emergencyContactController,
                            placeholder: const Text('Emergency contact number'),
                            keyboardType: TextInputType.phone,
                            validator: (value) {
                              if (value.isEmpty) {
                                return 'Please enter emergency contact';
                              }
                              if (!RegExp(r'^\d{10}$').hasMatch(value)) {
                                return 'Please enter a valid 10-digit number';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        ShadButton.outline(
                          onPressed: _pickContact,
                          child: Icon(
                            Icons.contacts,
                            color: Theme.of(context).primaryColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _buildQuestionSection(
                    'When was your last period?',
                    Row(
                      children: [
                        Expanded(
                          child: ShadButton.secondary(
                            onPressed: () async {
                              final today = NepaliDateTime.now();
                              final picked = await picker
                                  .showMaterialDatePicker(
                                    context: context,
                                    initialDate: _selectedDate ?? today,
                                    firstDate: NepaliDateTime(2000),
                                    lastDate: NepaliDateTime.now(),
                                    initialDatePickerMode: DatePickerMode.day,
                                  );

                              if (picked != null) {
                                setState(() {
                                  _selectedDate = picked;
                                });
                              }
                            },
                            icon: const Icon(LucideIcons.calendar),
                            child: Text(
                              _selectedDate != null
                                  ? NepaliDateFormat(
                                    'yyyy-MM-dd',
                                  ).format(_selectedDate!)
                                  : 'Select date',
                              style: TextStyle(
                                color:
                                    _selectedDate != null
                                        ? Colors.black87
                                        : Colors.black54,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  Center(
                    child: ShadButton(
                      onPressed: _selectedDate == null ? null : _saveAnswers,
                      enabled:
                          _selectedDate != null &&
                          _formKey.currentState?.validate() == true,

                      child: Text('Continue'),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildQuestionSection(String title, Widget child) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 32),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w500,
              color: Colors.grey[800],
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _selectedIndex,
        children: [
          const CalendarTab(),
          const VaccinationTab(),
          const MedicalTestsTab(), // New tab
          const EmergencyCallTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        backgroundColor: const Color.fromARGB(
          255,
          233,
          224,
          224,
        ), // Change to a light grey for differentiation
        elevation: 4,
        selectedIndex: _selectedIndex,
        onDestinationSelected: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(LucideIcons.calendar, color: Colors.deepPurple),
            label: 'Calendar',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.listTodo, color: Colors.teal),
            label: 'Vaccination',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.stethoscope, color: Colors.orange),
            label: 'Tests',
          ),
          NavigationDestination(
            icon: Icon(LucideIcons.phone, color: Colors.redAccent),
            label: 'Emergency',
          ),
        ],
      ),
    );
  }
}

class MedicalTestItem {
  final String name;
  final String description;
  final String timing;
  final String type; // Blood, Ultrasound, etc
  final int week; // Add week number
  bool isCompleted;

  MedicalTestItem({
    required this.name,
    required this.description,
    required this.timing,
    required this.type,
    required this.week, // Make week required
    this.isCompleted = false,
  });
}

// Update the prenatalTests array with required tests for specific weeks
final List<MedicalTestItem> prenatalTests = [
  MedicalTestItem(
    name: 'Blood Grouping',
    description:
        'Determines a person\'s blood type and Rh factor, and screens for red cell antibodies.',
    timing: 'Week 5',
    type: 'Blood',
    week: 5,
  ),
  MedicalTestItem(
    name: 'RH Typing',
    description: 'Checks the Rh factor of the blood.',
    timing: 'Week 5',
    type: 'Blood',
    week: 5,
  ),
  MedicalTestItem(
    name: 'Serology',
    description: 'Tests for infections such as syphilis and HIV.',
    timing: 'Week 5',
    type: 'Blood',
    week: 5,
  ),
  MedicalTestItem(
    name: 'Complete Blood Count',
    description: 'Checks overall health and detects a variety of disorders.',
    timing: 'Week 5',
    type: 'Blood',
    week: 5,
  ),
  MedicalTestItem(
    name: 'Thyroid Function Test',
    description: 'Checks thyroid hormone levels.',
    timing: 'Week 5',
    type: 'Blood',
    week: 5,
  ),
  MedicalTestItem(
    name: 'Blood Sugar',
    description: 'Checks blood sugar levels to screen for diabetes.',
    timing: 'Week 5',
    type: 'Blood',
    week: 5,
  ),
  MedicalTestItem(
    name: 'USG and Double Marker Test',
    description:
        'Ultrasound and blood test for screening chromosomal abnormalities.',
    timing: 'Week 11',
    type: 'Combined',
    week: 11,
  ),
  MedicalTestItem(
    name: 'Quadruple Test',
    description: 'Blood test to assess the risk of certain birth defects.',
    timing: 'Week 16',
    type: 'Blood',
    week: 16,
  ),
  MedicalTestItem(
    name: 'Anomaly Scan',
    description: 'Detailed ultrasound to check for fetal abnormalities.',
    timing: 'Week 18',
    type: 'Ultrasound',
    week: 18,
  ),
  MedicalTestItem(
    name: 'Glucose Challenge Test',
    description: 'Gestational diabetes screening.',
    timing: 'Week 24',
    type: 'Blood',
    week: 24,
  ),
  MedicalTestItem(
    name: 'USG',
    description: 'Routine ultrasound to monitor fetal development.',
    timing: 'Week 28',
    type: 'Ultrasound',
    week: 28,
  ),
  MedicalTestItem(
    name: 'USG',
    description: 'Routine ultrasound to monitor fetal development.',
    timing: 'Week 32',
    type: 'Ultrasound',
    week: 32,
  ),
  MedicalTestItem(
    name: 'USG',
    description: 'Final ultrasound to check fetal position and well-being.',
    timing: 'Week 38',
    type: 'Ultrasound',
    week: 38,
  ),
  MedicalTestItem(
    name: 'Visit Obstetrician',
    description:
        'Consult with your obstetrician for information about delivery.',
    timing: 'Week 38',
    type: 'Consultation',
    week: 38,
  ),
];

// First, let's create a class to store weekly pregnancy information
class PregnancyWeekInfo {
  final int week;
  final String title;
  final String description;
  final List<String> keyPoints;
  final List<String> tips;
  final List<String> medications;

  PregnancyWeekInfo({
    required this.week,
    required this.title,
    required this.description,
    this.keyPoints = const [],
    this.tips = const [],
    this.medications = const [],
  });
}

// Array to store weekly information
final List<PregnancyWeekInfo> pregnancyWeeklyInfo = [
  PregnancyWeekInfo(
    week: 1,
    title: 'Week 1: Beginning of Your Pregnancy',
    description:
        'Your pregnancy journey begins with the first day of your last menstrual period.',
    keyPoints: [
      'Pregnancy is calculated from the first day of your last period',
    ],
    tips: [
      'Start taking folic acid supplements',
      'Maintain a healthy diet',
      'Avoid alcohol and smoking',
      'Avoid any medication use',
    ],
    medications: ['Folic acid'],
  ),
  PregnancyWeekInfo(
    week: 2,
    title: 'Week 2: Preparing for Conception',
    description:
        'Your body continues preparing for possible conception as ovulation approaches.',
    keyPoints: [
      'Ovulation typically occurs during this week',
      'Egg is released and ready for fertilization',
    ],
    tips: [
      'Track your ovulation',
      'Maintain a healthy lifestyle',
      'Continue prenatal vitamins',
    ],
    medications: ['Folic acid'],
  ),
  PregnancyWeekInfo(
    week: 3,
    title: 'Week 3: Fertilization',
    description:
        'If conception occurs, the fertilized egg begins its journey to the uterus.',
    keyPoints: [
      'Fertilization may occur',
      'Cell division begins',
      'Implantation preparation starts',
    ],
    tips: [
      'Stay hydrated',
      'Get adequate rest',
      'Continue healthy eating habits',
    ],
    medications: ['Folic acid'],
  ),
  PregnancyWeekInfo(
    week: 4,
    title: 'Week 4: Implantation',
    description:
        'The fertilized egg implants in the uterus and pregnancy hormone levels begin to rise.',
    keyPoints: [
      'Implantation occurs',
      'Pregnancy hormones start producing',
      'First missed period',
    ],
    tips: [
      'Take a pregnancy test',
      'Schedule first prenatal visit',
      'Avoid x-ray and radiation',
    ],
    medications: ['Folic acid'],
  ),
  PregnancyWeekInfo(
    week: 5,
    title: 'Week 5: Early Embryo Development',
    description:
        'Your baby is now about the size of a sesame seed and major organs begin forming.',
    keyPoints: [
      'Neural tube develops',
      'Heart begins to form',
      'First signs of morning sickness may appear',
    ],
    tips: [
      'If excessive vomiting follow up with your obstetrician',
      'Eat small, frequent meals',
      'Get plenty of rest',
      'Stay active with gentle exercise',
    ],
    medications: ['Folic acid'],
  ),
  PregnancyWeekInfo(
    week: 6,
    title: 'Week 6: Rapid Growth',
    description:
        'Your baby\'s heart starts beating and facial features begin to form.',
    keyPoints: [
      'Heartbeat begins',
      'Face starts forming',
      'Arms and legs begin developing',
    ],
    tips: [
      'Manage morning sickness by eating small meals.',
      'Stay hydrated',
      'Get regular prenatal care',
    ],
    medications: ['Folic acid'],
  ),
  PregnancyWeekInfo(
    week: 7,
    title: 'Week 7: Continued Development',
    description:
        'Baby is now the size of a blueberry and continues rapid development.',
    keyPoints: [
      'Brain development accelerates',
      'Limb buds grow longer',
      'Digestive system forms',
    ],
    tips: [
      'Eat protein-rich foods',
      'Rest when needed',
      'Stay active as comfortable',
    ],
    medications: ['Folic acid'],
  ),
  PregnancyWeekInfo(
    week: 8,
    title: 'Week 8: Major Organ Development',
    description:
        'All major organs and structures have formed and continue to develop.',
    keyPoints: [
      'Major organs forming',
      'Bones begin to harden',
      'Tiny movements begin',
    ],
    tips: [
      'Attend prenatal appointments',
      'Take prescribed supplements',
      'Avoid overheating',
    ],
    medications: ['Folic acid'],
  ),
  PregnancyWeekInfo(
    week: 9,
    title: 'Week 9: Fetal Stage Begins',
    description:
        'Your baby is now officially a fetus and about the size of a grape.',
    keyPoints: [
      'External features more defined',
      'Muscles developing',
      'Essential organs functioning',
    ],
    tips: ['Continue regular exercise', 'Maintain dental hygiene'],
    medications: ['Folic acid'],
  ),
  PregnancyWeekInfo(
    week: 10,
    title: 'Week 10: End of Embryonic Period',
    description:
        'Your baby\'s vital organs are formed and beginning to function.',
    keyPoints: [
      'Organs start working',
      'Facial features more defined',
      'Limbs can move',
    ],
    tips: ['Stay well-hydrated', 'Do Kegel exercises', 'Plan maternity wear'],
    medications: ['Folic acid'],
  ),
  PregnancyWeekInfo(
    week: 11,
    title: 'Week 11: Growth Acceleration',
    description:
        'Your baby is growing rapidly and developing more defined features.',
    keyPoints: [
      'Hair follicles form',
      'Nail beds develop',
      'Gender organs developing',
    ],
    tips: ['Eat iron-rich foods', 'Stay active safely', 'Rest adequately'],
    medications: ['Folic acid'],
  ),
  PregnancyWeekInfo(
    week: 12,
    title: 'Week 12: First Trimester Milestone',
    description: 'Your baby is now about the size of a lime and very active.',
    keyPoints: [
      'Reflexes developing',
      'Kidneys producing urine',
      'Brain development continues',
    ],
    tips: [
      'Plan pregnancy announcement',
      'Continue exercise routine',
      'Maintain healthy diet',
    ],
    medications: ['Folic acid'],
  ),
  PregnancyWeekInfo(
    week: 13,
    title: 'Week 13: Second Trimester Begins',
    description:
        'Your baby\'s essential systems are in place and continuing to mature.',
    keyPoints: [
      'Vocal cords form',
      'Bone marrow makes blood cells',
      'Intestines move to abdomen',
    ],
    tips: [
      'Start pregnancy exercises',
      'Plan maternity shopping',
      'Consider prenatal classes',
    ],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 14,
    title: 'Week 14: Rapid Growth Phase',
    description:
        'Your baby is growing quickly and developing more defined features.',
    keyPoints: [
      'Gender may be visible',
      'Facial muscles developing',
      'Practice breathing movements',
    ],
    tips: [
      'Start sleeping on side',
      'Continue exercise routine',
      'Stay well-hydrated',
    ],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 15,
    title: 'Week 15: Active Development',
    description:
        'Your baby is becoming more active and can move all joints and limbs.',
    keyPoints: ['Skeleton developing', 'Taste buds forming', 'May sense light'],
    tips: [
      'Monitor weight gain',
      'Do stretching exercises',
      'Plan nursery setup',
    ],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 16,
    title: 'Week 16: Continued Growth',
    description:
        'Your baby can make facial expressions and is about the size of an avocado.',
    keyPoints: [
      'Heart pumping blood',
      'Making sucking movements',
      'Growing toenails',
    ],
    tips: [
      'Start moisturizing belly',
      'Do pelvic exercises',
      'Plan maternity leave',
    ],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 17,
    title: 'Week 17: Movement Increases',
    description:
        'You might start feeling your baby\'s movements, called "quickening."',
    keyPoints: [
      'Fat accumulation begins',
      'Sweat glands develop',
      'Movement more coordinated',
    ],
    tips: [
      'Track baby movements',
      'Continue exercise routine',
      'Plan baby shopping',
    ],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 18,
    title: 'Week 18: Baby\'s Growth Spurt',
    description:
        'Your baby is having a growth spurt and developing stronger bones.',
    keyPoints: ['Ears stand out', 'Nervous system maturing', 'Baby yawning'],
    tips: [
      'Attend prenatal classes',
      'Do pregnancy yoga',
      'Plan hospital tour',
    ],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 19,
    title: 'Week 19: Sensory Development',
    description:
        'Your baby\'s senses are developing, including touch, taste, and sound.',
    keyPoints: [
      'Vernix coating forms',
      'Brain develops specialized areas',
      'Sleep cycles establish',
    ],
    tips: ['Talk to your baby', 'Stay active safely', 'Plan childcare options'],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 20,
    title: 'Week 20: Halfway Point',
    description:
        'You\'re halfway through your pregnancy! Your baby is about the size of a banana.',
    keyPoints: ['Can hear sounds clearly', 'Moving regularly', 'Growing hair'],
    tips: [
      'Schedule anatomy scan',
      'Continue exercise',
      'Plan birth preferences',
    ],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 21,
    title: 'Week 21: Active Baby',
    description:
        'Your baby is very active and you may feel frequent movements.',
    keyPoints: [
      'Digestive system developing',
      'Regular sleep patterns',
      'Stronger movements',
    ],
    tips: ['Monitor movements', 'Practice relaxation', 'Plan nursery setup'],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 22,
    title: 'Week 22: Continued Development',
    description: 'Your baby\'s features are becoming more distinct.',
    keyPoints: [
      'Eyebrows and eyelashes appear',
      'Fingernails fully formed',
      'Developing sense of touch',
    ],
    tips: ['Do stretching exercises', 'Stay hydrated', 'Plan maternity photos'],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 23,
    title: 'Week 23: Rapid Brain Growth',
    description:
        'Your baby\'s brain is growing rapidly and developing more every day.',
    keyPoints: [
      'Brain growing quickly',
      'Blood vessels developing',
      'Can hear your voice',
    ],
    tips: [
      'Read to your baby',
      'Practice breathing exercises',
      'Consider childbirth classes',
    ],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 24,
    title: 'Week 24: Viability Milestone',
    description: 'Your baby reaches a significant milestone of viability.',
    keyPoints: ['Lungs developing', 'Real hair growing', 'Face fully formed'],
    tips: [
      'Monitor blood pressure',
      'Continue regular exercise',
      'Plan hospital bag',
    ],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 25,
    title: 'Week 25: Active Development',
    description: 'Your baby is gaining weight and developing more fat stores.',
    keyPoints: [
      'Spine strengthening',
      'Blood vessels developing in lungs',
      'Responding to touch',
    ],
    tips: [
      'Track kick counts',
      'Practice pelvic exercises',
      'Plan pediatrician visit',
    ],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 26,
    title: 'Week 26: Brain Development',
    description:
        'Your baby\'s brain is developing rapidly and eyes beginning to open.',
    keyPoints: ['Eyes opening', 'Breathing practice', 'Brain wave activity'],
    tips: ['Get adequate rest', 'Stay active safely', 'Prepare birth plan'],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 27,
    title: 'Week 27: Third Trimester Begins',
    description: 'You\'re entering the final trimester of pregnancy.',
    keyPoints: [
      'Brain activity increasing',
      'Sleep patterns developing',
      'Can hiccup',
    ],
    tips: [
      'Monitor contractions',
      'Continue exercise routine',
      'Pack hospital bag',
    ],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 28,
    title: 'Week 28: Rapid Growth',
    description: 'Your baby is growing rapidly and developing more fat.',
    keyPoints: ['Eyes can blink', 'Breathing practice', 'Brain wave activity'],
    tips: ['Track movements', 'Rest frequently', 'Prepare nursery'],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 29,
    title: 'Week 29: Development Continues',
    description: 'Your baby\'s muscles and lungs are maturing.',
    keyPoints: [
      'Muscles strengthening',
      'Lungs maturing',
      'Head growing bigger',
    ],
    tips: ['Practice relaxation', 'Stay hydrated', 'Finalize birth plan'],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 30,
    title: 'Week 30: Brain Growth',
    description: 'Your baby\'s brain is growing rapidly and body filling out.',
    keyPoints: [
      'Brain growth spurt',
      'Red blood cell production',
      'Stronger movements',
    ],
    tips: ['Monitor kick counts', 'Practice breathing', 'Install car seat'],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 31,
    title: 'Week 31: Rapid Development',
    description: 'Your baby is gaining weight and developing more fat stores.',
    keyPoints: [
      'Rapid weight gain',
      'Digestive system maturing',
      'More defined sleep cycles',
    ],
    tips: ['Rest frequently', 'Stay active safely', 'Prepare for birth'],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 32,
    title: 'Week 32: Final Preparations',
    description: 'Your baby is practicing breathing and other vital functions.',
    keyPoints: [
      'Practicing breathing',
      'Toenails formed',
      'Getting into position',
    ],
    tips: ['Monitor contractions', 'Pack hospital bag', 'Plan postpartum care'],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 33,
    title: 'Week 33: Continued Growth',
    description: 'Your baby is gaining weight rapidly and bones hardening.',
    keyPoints: [
      'Bones hardening',
      'Immune system developing',
      'Coordinated movements',
    ],
    tips: ['Rest adequately', 'Stay hydrated', 'Prepare for baby'],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 34,
    title: 'Week 34: Final Month Begins',
    description:
        'Your baby\'s organs are fully developed and continuing to mature.',
    keyPoints: ['Organs maturing', 'Fingernails grown', 'Strong kicks'],
    tips: ['Monitor movements', 'Practice relaxation', 'Finish preparations'],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 35,
    title: 'Week 35: Getting Ready',
    description: 'Your baby is gaining weight and preparing for birth.',
    keyPoints: [
      'Lungs nearly mature',
      'Gaining weight steadily',
      'Head may engage',
    ],
    tips: ['Rest frequently', 'Stay active safely', 'Prepare home'],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 36,
    title: 'Week 36: Final Preparations',
    description: 'Your baby is nearly full term and preparing for birth.',
    keyPoints: [
      'Head engaging',
      'Immune system strengthening',
      'Full-term approaching',
    ],
    tips: ['Monitor contractions', 'Rest adequately', 'Finish preparations'],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 37,
    title: 'Week 37: Early Term',
    description:
        'Your baby is considered early term and could arrive any time.',
    keyPoints: ['Fully developed', 'Practicing breathing', 'Head usually down'],
    tips: ['Watch for labor signs', 'Rest frequently', 'Stay prepared'],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 38,
    title: 'Week 38: Almost There',
    description: 'Your baby is continuing to mature and prepare for birth.',
    keyPoints: ['Brain still developing', 'Gaining weight', 'Strong movements'],
    tips: [
      'Visit obstetrician to plan for delivery',
      'Monitor contractions',
      'Stay active safely',
      'Rest adequately',
    ],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 39,
    title: 'Week 39: Full Term',
    description: 'Your baby is full term and could arrive any day.',
    keyPoints: ['Fully developed', 'Ready for birth', 'Final position'],
    tips: ['Watch for labor signs', 'Stay close to home', 'Rest frequently'],
    medications: ['Iron tablets and calcium'],
  ),
  PregnancyWeekInfo(
    week: 40,
    title: 'Week 40: Due Date',
    description:
        'You\'ve reached your due date! Baby could arrive any time now.',
    keyPoints: ['Fully mature', 'Ready for outside world', 'Birth imminent'],
    tips: [
      'Monitor movements',
      'Stay prepared',
      'Contact provider with concerns',
    ],
    medications: ['Iron tablets and calcium up to 6 weeks postpartum'],
  ),
];

class MedicalTestsTab extends StatefulWidget {
  const MedicalTestsTab({super.key});

  @override
  State<MedicalTestsTab> createState() => _MedicalTestsTabState();
}

class _MedicalTestsTabState extends State<MedicalTestsTab> {
  @override
  void initState() {
    super.initState();
    _loadTestStatus(); // Load test status on initialization
  }

  Future<void> _loadTestStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final testData = prefs.getStringList('medicalTests');
    if (testData != null) {
      final decoded =
          testData.map((e) => json.decode(e) as Map<String, dynamic>).toList();
      for (var i = 0; i < prenatalTests.length; i++) {
        if (i < decoded.length) {
          prenatalTests[i].isCompleted = decoded[i]['isCompleted'];
        }
      }
    }
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: prenatalTests.length,
            itemBuilder: (context, index) {
              final test = prenatalTests[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color: test.isCompleted ? Colors.grey[200] : null,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            // Test == Blood, Droplet, Test == Ultrasound, Baby, Test == Swab, Virus
                            test.type == 'Blood'
                                ? LucideIcons.syringe
                                : test.type == 'Ultrasound'
                                ? LucideIcons.baby
                                : LucideIcons.worm,
                            color: Theme.of(context).primaryColor,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              test.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                decoration:
                                    test.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                color:
                                    test.isCompleted ? Colors.grey[600] : null,
                              ),
                            ),
                          ),
                          ShadCheckbox(
                            value: test.isCompleted,
                            onChanged: (value) {
                              setState(() {
                                test.isCompleted = value ?? false;
                              });
                              _saveTestStatus();
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        test.description,
                        style: TextStyle(
                          color: test.isCompleted ? Colors.grey[600] : null,
                          decoration:
                              test.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'When: ${test.timing}',
                        style: TextStyle(
                          color: test.isCompleted ? Colors.grey[600] : null,
                          fontWeight: FontWeight.w500,
                          decoration:
                              test.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

final List<VaccinationItem> motherVaccinations = [
  VaccinationItem(
    name: 'Tetanus Toxoid (TT) - First Dose',
    description: 'To protect mother and baby from tetanus',
    timing: 'First antenatal visit (as early as possible)',
  ),
  VaccinationItem(
    name: 'Tetanus Toxoid (TT) - Second Dose',
    description: 'Second dose of tetanus protection',
    timing: '4 weeks after first dose',
  ),
  VaccinationItem(
    name: 'Tdap Vaccine',
    description:
        'Protects against tetanus, diphtheria, and pertussis (whooping cough)',
    timing: 'Between 27-36 weeks of pregnancy',
  ),
  VaccinationItem(
    name: 'Inactivated Influenza (Flu) Vaccine',
    description: 'Annual flu protection for mother and baby',
    timing: 'Any trimester during flu season',
  ),
  VaccinationItem(
    name: 'Hepatitis B (if at risk)',
    description: 'Protection against Hepatitis B infection',
    timing: 'Any time during pregnancy if at risk',
  ),
];

final List<VaccinationItem> childVaccinations = [
  // At Birth
  VaccinationItem(
    name: 'BCG',
    description: 'Protection against tuberculosis',
    timing: 'At birth (within 24 hours)',
  ),
  VaccinationItem(
    name: 'OPV-0 (Oral Polio Vaccine)',
    description: 'First dose of polio protection',
    timing: 'At birth (within 24 hours)',
  ),
  VaccinationItem(
    name: 'Hepatitis B - Birth Dose',
    description: 'First dose of Hepatitis B protection',
    timing: 'At birth (within 24 hours)',
  ),

  // 6 Weeks
  VaccinationItem(
    name: 'DPT-1',
    description: 'First dose of Diphtheria, Pertussis, Tetanus vaccine',
    timing: '6 weeks',
  ),
  VaccinationItem(
    name: 'OPV-1',
    description: 'Second dose of Oral Polio Vaccine',
    timing: '6 weeks',
  ),
  VaccinationItem(
    name: 'Hepatitis B - Second Dose',
    description: 'Second dose of Hepatitis B vaccine',
    timing: '6 weeks',
  ),
  VaccinationItem(
    name: 'Hib-1',
    description: 'First dose of Haemophilus influenzae type b vaccine',
    timing: '6 weeks',
  ),
  VaccinationItem(
    name: 'PCV-1',
    description: 'First dose of Pneumococcal Conjugate Vaccine',
    timing: '6 weeks',
  ),
  VaccinationItem(
    name: 'Rotavirus-1',
    description: 'First dose of Rotavirus vaccine',
    timing: '6 weeks',
  ),

  // 10 Weeks
  VaccinationItem(
    name: 'DPT-2',
    description: 'Second dose of DPT vaccine',
    timing: '10 weeks',
  ),
  VaccinationItem(
    name: 'OPV-2',
    description: 'Third dose of Oral Polio Vaccine',
    timing: '10 weeks',
  ),
  VaccinationItem(
    name: 'Hib-2',
    description: 'Second dose of Hib vaccine',
    timing: '10 weeks',
  ),
  VaccinationItem(
    name: 'PCV-2',
    description: 'Second dose of Pneumococcal vaccine',
    timing: '10 weeks',
  ),
  VaccinationItem(
    name: 'Rotavirus-2',
    description: 'Second dose of Rotavirus vaccine',
    timing: '10 weeks',
  ),

  // 14 Weeks
  VaccinationItem(
    name: 'DPT-3',
    description: 'Third dose of DPT vaccine',
    timing: '14 weeks',
  ),
  VaccinationItem(
    name: 'OPV-3',
    description: 'Fourth dose of Oral Polio Vaccine',
    timing: '14 weeks',
  ),
  VaccinationItem(
    name: 'Hib-3',
    description: 'Third dose of Hib vaccine',
    timing: '14 weeks',
  ),
  VaccinationItem(
    name: 'PCV-3',
    description: 'Third dose of Pneumococcal vaccine',
    timing: '14 weeks',
  ),
  VaccinationItem(
    name: 'Rotavirus-3',
    description: 'Third dose of Rotavirus vaccine',
    timing: '14 weeks',
  ),
  VaccinationItem(
    name: 'IPV',
    description: 'Inactivated Polio Vaccine',
    timing: '14 weeks',
  ),

  // 9-12 Months
  VaccinationItem(
    name: 'Measles-1',
    description: 'First dose of Measles vaccine',
    timing: '9 months',
  ),
  VaccinationItem(
    name: 'JE Vaccine',
    description: 'Japanese Encephalitis vaccine',
    timing: '12 months',
  ),

  // 12-15 Months
  VaccinationItem(
    name: 'MMR',
    description: 'Measles, Mumps, and Rubella vaccine',
    timing: '12-15 months',
  ),
  VaccinationItem(
    name: 'PCV Booster',
    description: 'Booster dose of Pneumococcal vaccine',
    timing: '12-15 months',
  ),

  // 16-24 Months
  VaccinationItem(
    name: 'DPT First Booster',
    description: 'First booster dose of DPT vaccine',
    timing: '16-24 months',
  ),
  VaccinationItem(
    name: 'OPV Booster',
    description: 'Booster dose of Oral Polio Vaccine',
    timing: '16-24 months',
  ),
  VaccinationItem(
    name: 'Measles-2',
    description: 'Second dose of Measles vaccine',
    timing: '16-24 months',
  ),

  // 5-6 Years
  VaccinationItem(
    name: 'DPT Second Booster',
    description: 'Second booster dose of DPT vaccine',
    timing: '5-6 years',
  ),
  VaccinationItem(
    name: 'OPV Second Booster',
    description: 'Second booster dose of Oral Polio Vaccine',
    timing: '5-6 years',
  ),
];

Future<void> _saveTestStatus() async {
  final prefs = await SharedPreferences.getInstance();
  final testData =
      prenatalTests
          .map(
            (test) => json.encode({
              'name': test.name,
              'isCompleted': test.isCompleted,
            }),
          )
          .toList();
  await prefs.setStringList('medicalTests', testData);
}

// Based on ACOG recommendations
final Map<String, String> testGuidelines = {
  'NIPT': 'Recommended for all pregnancies regardless of risk factors',
  'Glucose Test': 'Required for all pregnancies between 24-28 weeks',
  'Group B Strep': 'Mandatory screening at 35-37 weeks gestation',
};

class CalendarTab extends StatefulWidget {
  const CalendarTab({super.key});

  @override
  State<CalendarTab> createState() => _CalendarTabState();
}

class _CalendarTabState extends State<CalendarTab> {
  final ValueNotifier<NepaliDateTime> _selectedDate = ValueNotifier(
    NepaliDateTime.now(),
  );
  NepaliDateTime? _lastPeriodDate;
  List<VaccinationDate> _vaccinationDates = [];

  @override
  void initState() {
    super.initState();
    _loadLastPeriodDate();
  }

  Future<void> _loadLastPeriodDate() async {
    final prefs = await SharedPreferences.getInstance();
    final dateStr = prefs.getString('lastPeriod');
    if (dateStr != null) {
      setState(() {
        _lastPeriodDate = NepaliDateTime.fromDateTime(DateTime.parse(dateStr));
        _calculateVaccinationDates(); // Calculate vaccination dates after loading last period
      });
    }
  }

  void _calculateVaccinationDates() {
    if (_lastPeriodDate == null) return;

    _vaccinationDates = [];

    // Calculate expected delivery date (40 weeks from LMP)
    final expectedDelivery = _lastPeriodDate!.add(const Duration(days: 40 * 7));

    // Add mother's vaccinations
    // TT First Dose - at first visit (start of pregnancy)
    _vaccinationDates.add(
      VaccinationDate(
        date: _lastPeriodDate!.add(const Duration(days: 20 * 7)),
        vaccinations: [motherVaccinations[0]], // First TT dose
      ),
    );

    // TT Second Dose - 4 weeks after first dose
    _vaccinationDates.add(
      VaccinationDate(
        date: _lastPeriodDate!.add(const Duration(days: 24 * 7)),
        vaccinations: [motherVaccinations[1]], // Second TT dose
      ),
    );

    // Tdap - between 27-36 weeks (using week 28)
    _vaccinationDates.add(
      VaccinationDate(
        date: _lastPeriodDate!.add(const Duration(days: 28 * 7)),
        vaccinations: [motherVaccinations[2]], // Tdap vaccine
      ),
    );

    // Flu vaccine can be given in any trimester (adding at week 16)
    _vaccinationDates.add(
      VaccinationDate(
        date: _lastPeriodDate!.add(const Duration(days: 16 * 7)),
        vaccinations: [motherVaccinations[3]], // Flu vaccine
      ),
    );

    // Child vaccinations start after expected delivery date

    // Birth vaccines (at delivery)
    _vaccinationDates.add(
      VaccinationDate(
        date: expectedDelivery,
        vaccinations:
            childVaccinations.where((v) => v.timing.contains('birth')).toList(),
      ),
    );

    // 6 weeks after birth
    _vaccinationDates.add(
      VaccinationDate(
        date: expectedDelivery.add(const Duration(days: 42)),
        vaccinations:
            childVaccinations
                .where((v) => v.timing.contains('6 weeks'))
                .toList(),
      ),
    );

    // 10 weeks after birth
    _vaccinationDates.add(
      VaccinationDate(
        date: expectedDelivery.add(const Duration(days: 70)),
        vaccinations:
            childVaccinations
                .where((v) => v.timing.contains('10 weeks'))
                .toList(),
      ),
    );

    // 14 weeks after birth
    _vaccinationDates.add(
      VaccinationDate(
        date: expectedDelivery.add(const Duration(days: 98)),
        vaccinations:
            childVaccinations
                .where((v) => v.timing.contains('14 weeks'))
                .toList(),
      ),
    );

    // 9 months after birth
    _vaccinationDates.add(
      VaccinationDate(
        date: expectedDelivery.add(const Duration(days: 270)),
        vaccinations:
            childVaccinations
                .where((v) => v.timing.contains('9 months'))
                .toList(),
      ),
    );

    // 12 months after birth
    _vaccinationDates.add(
      VaccinationDate(
        date: expectedDelivery.add(const Duration(days: 365)),
        vaccinations:
            childVaccinations
                .where((v) => v.timing.contains('12 months'))
                .toList(),
      ),
    );

    // 15 months after birth
    _vaccinationDates.add(
      VaccinationDate(
        date: expectedDelivery.add(const Duration(days: 450)),
        vaccinations:
            childVaccinations
                .where((v) => v.timing.contains('15 months'))
                .toList(),
      ),
    );

    // 24 months after birth
    _vaccinationDates.add(
      VaccinationDate(
        date: expectedDelivery.add(const Duration(days: 730)),
        vaccinations:
            childVaccinations
                .where((v) => v.timing.contains('24 months'))
                .toList(),
      ),
    );
  }

  Color _getWeekColor(int week, NepaliDateTime date) {
    if (_lastPeriodDate == null) return Colors.transparent;

    // Check if this is a vaccination date
    final isVaccinationDate = _vaccinationDates.any(
      (vd) => _isSameDay(vd.date, date),
    );

    // Check if this week has a medical test
    final hasMedicalTest = prenatalTests.any((test) => test.week == week);

    // First, handle vaccination highlighting
    if (isVaccinationDate) {
      // Check if it's a mother's vaccination (during pregnancy) or child's (after delivery)
      final isPregnancyVaccination =
          date.difference(_lastPeriodDate!).inDays <= 40 * 7;
      if (isPregnancyVaccination) {
        return HSLColor.fromAHSL(
          0.8,
          0.0,
          0.7,
          0.7,
        ).toColor(); // Pink for mother's vaccinations
      } else {
        return HSLColor.fromAHSL(
          0.8,
          200.0,
          0.7,
          0.7,
        ).toColor(); // Blue for child's vaccinations
      }
    }

    // Then, handle medical test highlighting
    if (hasMedicalTest) {
      return HSLColor.fromAHSL(
        0.8,
        280.0,
        0.7,
        0.7,
      ).toColor(); // Purple for medical tests
    }

    // Finally, handle pregnancy week highlighting (only up to 40 weeks)
    if (week > 0 && week <= 40) {
      final hue = (week * 25) % 360; // Create distinct colors for each week
      return HSLColor.fromAHSL(
        0.5, // Increased opacity from 0.3 to 0.5
        hue.toDouble(),
        0.8, // Increased saturation from 0.6 to 0.8
        0.85, // Adjusted lightness from 0.9 to 0.85 for stronger colors
      ).toColor();
    }

    return Colors.transparent;
  }

  bool _isSameDay(NepaliDateTime a, NepaliDateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    final currentWeek = _calculatePregnancyWeek(NepaliDateTime.now());

    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(16),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 20),
                Text(
                  currentWeek > 0
                      ? 'Week $currentWeek of Pregnancy'
                      : 'Pregnancy Calendar',
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Last Period: ${_lastPeriodDate != null ? NepaliDateFormat('yyyy/MM/dd').format(_lastPeriodDate!) : 'Not set'}',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: picker.CalendarDatePicker(
            initialDate: NepaliDateTime.now(),
            firstDate: NepaliDateTime(2070),
            lastDate: NepaliDateTime(2090),
            onDateChanged: (date) => _selectedDate.value = date,
            dayBuilder: (dayToBuild) {
              final weekNumber = _calculatePregnancyWeek(dayToBuild);
              final isSelected =
                  dayToBuild.year == _selectedDate.value.year &&
                  dayToBuild.month == _selectedDate.value.month &&
                  dayToBuild.day == _selectedDate.value.day;

              return Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: _getWeekColor(weekNumber, dayToBuild),
                  border:
                      isSelected
                          ? Border.all(
                            color: Theme.of(context).primaryColor,
                            width: 2,
                          )
                          : null,
                ),
                child: Stack(
                  children: <Widget>[
                    Center(
                      child: Text(
                        '${dayToBuild.day}',
                        style: TextStyle(
                          color:
                              isSelected
                                  ? Theme.of(context).primaryColor
                                  : Colors.black87,
                          fontWeight: isSelected ? FontWeight.bold : null,
                        ),
                      ),
                    ),
                    if (_vaccinationDates.any(
                      (vd) => _isSameDay(vd.date, dayToBuild),
                    ))
                      Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            },
            selectedDayDecoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
              shape: BoxShape.circle,
              border: Border.all(
                color: Theme.of(context).primaryColor,
                width: 2,
              ),
            ),
            todayDecoration: BoxDecoration(
              border: Border.all(
                color: Theme.of(context).primaryColor.withValues(alpha: 0.5),
              ),
              shape: BoxShape.circle,
            ),
          ),
        ),
        Expanded(
          child: ValueListenableBuilder<NepaliDateTime>(
            valueListenable: _selectedDate,
            builder: (context, date, _) {
              final weekNumber = _calculatePregnancyWeek(date);

              if (weekNumber <= 0) {
                return const Center(
                  child: Text(
                    'Please select a date during or after your pregnancy',
                  ),
                );
              }

              return _buildDateDetails(date, weekNumber);
            },
          ),
        ),
      ],
    );
  }

  Widget _buildDateDetails(NepaliDateTime date, int weekNumber) {
    // Find vaccinations for this date
    final vaccinationsForDate =
        _vaccinationDates
            .where((vd) => _isSameDay(vd.date, date))
            .expand((vd) => vd.vaccinations)
            .where(
              (vaccine) => !vaccine.isCompleted,
            ) // Skip completed vaccinations
            .toList();

    // Find medical tests for this week
    final testsForWeek =
        prenatalTests
            .where(
              (test) => test.week == weekNumber && !test.isCompleted,
            ) // Skip completed tests
            .toList();

    if (vaccinationsForDate.isNotEmpty || testsForWeek.isNotEmpty) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (testsForWeek.isNotEmpty) ...[
              const Text(
                'Medical Tests This Week',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.purple,
                ),
              ),
              const SizedBox(height: 16),
              ...testsForWeek.map((test) => _buildMedicalTestCard(test)),
              const SizedBox(height: 16),
              const Divider(),
            ],
            if (vaccinationsForDate.isNotEmpty) ...[
              Text(
                weekNumber <= 40
                    ? 'Mother\'s Vaccinations Due Today'
                    : 'Child\'s Vaccinations Due Today',
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.red,
                ),
              ),
              const SizedBox(height: 16),
              ...vaccinationsForDate.map(
                (vaccine) => _buildVaccinationCard(vaccine),
              ),
            ],
            if (weekNumber > 0 && weekNumber <= 40) ...[
              const Divider(height: 32),
              _buildPregnancyInfo(weekNumber),
            ],
          ],
        ),
      );
    }

    // Show only pregnancy information for weeks 1-40
    if (weekNumber > 0 && weekNumber <= 40) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _buildPregnancyInfo(weekNumber),
      );
    }

    // For dates before pregnancy or after 40 weeks without vaccinations
    if (weekNumber <= 0) {
      return const Center(
        child: Text('Please select a date during or after your pregnancy'),
      );
    }

    return const Center(child: Text('No information available for this date'));
  }

  Widget _buildPregnancyInfo(int weekNumber) {
    final weekInfo = pregnancyWeeklyInfo[weekNumber - 1];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          weekInfo.title,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text(weekInfo.description),
        if (weekInfo.keyPoints.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(
            'Key Points:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          ...weekInfo.keyPoints.map(
            (point) => Padding(
              padding: const EdgeInsets.only(left: 16, top: 4),
              child: Row(
                children: [
                  Icon(
                    Icons.check_circle,
                    color: Colors.green,
                  ), // Icon for key points
                  const SizedBox(width: 8),
                  Expanded(child: Text(point)),
                ],
              ),
            ),
          ),
        ],
        if (weekInfo.tips.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(
            'Tips:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          ...weekInfo.tips.map(
            (tip) => Padding(
              padding: const EdgeInsets.only(left: 16, top: 4),
              child: Row(
                children: [
                  Icon(Icons.lightbulb, color: Colors.amber), // Icon for tips
                  const SizedBox(width: 8),
                  Expanded(child: Text(tip)),
                ],
              ),
            ),
          ),
        ],
        if (weekInfo.medications.isNotEmpty) ...[
          const SizedBox(height: 16),
          const Text(
            'Medications:',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          ...weekInfo.medications.map(
            (med) => Padding(
              padding: const EdgeInsets.only(left: 16, top: 4),
              child: Row(
                children: [
                  Icon(
                    Icons.medication,
                    color: Colors.blue,
                  ), // Icon for medications
                  const SizedBox(width: 8),
                  Expanded(child: Text(med)),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildVaccinationCard(VaccinationItem vaccine) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              vaccine.name,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(vaccine.description),
            const SizedBox(height: 4),
            Text(
              'Timing: ${vaccine.timing}',
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMedicalTestCard(MedicalTestItem test) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  test.type == 'Blood'
                      ? LucideIcons.syringe
                      : test.type == 'Ultrasound'
                      ? LucideIcons.baby
                      : LucideIcons.worm,
                  color: Colors.purple,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    test.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(test.description),
            const SizedBox(height: 4),
            Text(
              'When: ${test.timing}',
              style: TextStyle(
                color: Theme.of(context).primaryColor,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  int _calculatePregnancyWeek(NepaliDateTime date) {
    if (_lastPeriodDate == null) return 0;

    // Calculate days between the dates
    final difference = date.difference(_lastPeriodDate!).inDays;

    // If date is before last period, return 0
    if (difference < 0) return 0;

    // Calculate week number (add 1 to start from week 1)
    final weekNumber = (difference ~/ 7) + 1;

    return weekNumber; // Remove the 40-week limit to allow child vaccination dates
  }
}

extension on Event {
  NepaliDateTime? get date => NepaliDateTime(year!, month, day);
}

class TodoListTab extends StatelessWidget {
  const TodoListTab({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: Text('Todo List Coming Soon'));
  }
}

class EmergencyCallTab extends StatefulWidget {
  const EmergencyCallTab({super.key});

  @override
  State<EmergencyCallTab> createState() => _EmergencyCallTabState();
}

class _EmergencyCallTabState extends State<EmergencyCallTab> {
  int _resetCounter = 0;
  bool _isPanicking = false;
  Timer? _panicTimer;
  Timer? _resetTimer;
  int _remainingSeconds = 3;

  @override
  void dispose() {
    _panicTimer?.cancel();
    _resetTimer?.cancel();
    super.dispose();
  }

  void _startPanicCountdown() {
    setState(() {
      _isPanicking = true;
      _remainingSeconds = 3;
    });

    _panicTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _remainingSeconds--;
      });

      if (_remainingSeconds <= 0) {
        timer.cancel();
        _makeEmergencyCall('102');
        setState(() {
          _isPanicking = false;
        });
      }
    });
  }

  void _cancelPanic() {
    _panicTimer?.cancel();
    setState(() {
      _isPanicking = false;
    });
  }

  Future<void> _makeEmergencyCall(String number) async {
    final url = Uri(scheme: 'tel', path: number);
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not make the call')),
        );
      }
    }
  }

  Future<void> _openNearbyHospitals() async {
    final url = Uri.parse(
      'https://www.google.com/maps/search/hospitals+near+me',
    );
    try {
      if (await canLaunchUrl(url)) {
        await launchUrl(url, mode: LaunchMode.externalApplication);
      } else {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Could not open maps')));
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Error opening maps')));
      }
    }
  }

  Future<void> _callEmergencyContact() async {
    final prefs = await SharedPreferences.getInstance();
    final contact = prefs.getString('emergencyContact');

    if (contact != null && contact.isNotEmpty) {
      await _makeEmergencyCall(contact);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('No emergency contact found')),
        );
      }
    }
  }

  Future<void> _resetData() async {
    _resetTimer?.cancel();

    setState(() {
      _resetCounter++;
    });

    _resetTimer = Timer(const Duration(seconds: 2), () {
      setState(() {
        _resetCounter = 0;
      });
    });

    if (_resetCounter >= 10) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      if (mounted) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const SplashScreen()),
          (route) => false,
        );
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Tap ${10 - _resetCounter} more times to reset'),
            duration: const Duration(seconds: 1),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            if (_isPanicking)
              Column(
                children: [
                  Text(
                    'Calling Emergency in $_remainingSeconds seconds',
                    style: const TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: Colors.red,
                    ),
                  ),
                  const SizedBox(height: 20),
                  ShadButton(
                    onPressed: _cancelPanic,
                    child: const Text('Cancel Emergency Call'),
                  ),
                  const SizedBox(height: 40),
                ],
              )
            else
              Container(
                width: 200,
                height: 200,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: Colors.red,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.red.withOpacity(0.3),
                      spreadRadius: 5,
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: _startPanicCountdown,
                    child: const Center(
                      child: Text(
                        'PANIC\n(Call 102)',
                        style: TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 40),
            ShadButton.outline(
              onPressed: _openNearbyHospitals,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(
                    Icons.local_hospital,
                    color: Colors.blue,
                  ), // Colorful icon
                  SizedBox(width: 8),
                  Text('Find Nearby Hospitals', style: TextStyle(fontSize: 18)),
                ],
              ),
            ),
            const SizedBox(height: 20),
            ShadButton.outline(
              onPressed: _callEmergencyContact,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: const [
                  Icon(
                    Icons.contact_phone,
                    color: Colors.green,
                  ), // Colorful icon
                  SizedBox(width: 8),
                  Text(
                    'Call Emergency Contact',
                    style: TextStyle(fontSize: 18),
                  ),
                ],
              ),
            ),
            const Spacer(),
            ShadButton.ghost(
              onPressed: _resetData,
              child: Text(
                'Reset Data${_resetCounter > 0 ? ' (${10 - _resetCounter})' : ''}',
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// First, let's create a model for vaccination items
class VaccinationItem {
  final String name;
  final String description;
  final String timing;
  bool isCompleted;

  VaccinationItem({
    required this.name,
    required this.description,
    required this.timing,
    this.isCompleted = false,
  });

  // Convert to/from JSON for storage
  Map<String, dynamic> toJson() => {
    'name': name,
    'description': description,
    'timing': timing,
    'isCompleted': isCompleted,
  };

  factory VaccinationItem.fromJson(Map<String, dynamic> json) =>
      VaccinationItem(
        name: json['name'],
        description: json['description'],
        timing: json['timing'],
        isCompleted: json['isCompleted'],
      );
}

class VaccinationTab extends StatefulWidget {
  const VaccinationTab({super.key});

  @override
  State<VaccinationTab> createState() => _VaccinationTabState();
}

class _VaccinationTabState extends State<VaccinationTab> {
  @override
  void initState() {
    super.initState();
    _loadVaccinationStatus();
  }

  Future<void> _loadVaccinationStatus() async {
    final prefs = await SharedPreferences.getInstance();

    // Load mother's vaccination status
    final motherData = prefs.getStringList('motherVaccinations');
    if (motherData != null) {
      final List<Map<String, dynamic>> decoded =
          motherData
              .map((e) => Map<String, dynamic>.from(json.decode(e)))
              .toList();

      for (var i = 0; i < motherVaccinations.length; i++) {
        if (i < decoded.length) {
          motherVaccinations[i].isCompleted = decoded[i]['isCompleted'];
        }
      }
    }

    // Load child's vaccination status
    final childData = prefs.getStringList('childVaccinations');
    if (childData != null) {
      final List<Map<String, dynamic>> decoded =
          childData
              .map((e) => Map<String, dynamic>.from(json.decode(e)))
              .toList();

      for (var i = 0; i < childVaccinations.length; i++) {
        if (i < decoded.length) {
          childVaccinations[i].isCompleted = decoded[i]['isCompleted'];
        }
      }
    }

    if (mounted) setState(() {});
  }

  Future<void> _saveVaccinationStatus() async {
    final prefs = await SharedPreferences.getInstance();

    // Save mother's vaccination status
    final motherData =
        motherVaccinations.map((e) => json.encode(e.toJson())).toList();
    await prefs.setStringList('motherVaccinations', motherData);

    // Save child's vaccination status
    final childData =
        childVaccinations.map((e) => json.encode(e.toJson())).toList();
    await prefs.setStringList('childVaccinations', childData);
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: 0,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Mother\'s Vaccinations'),
              Tab(text: 'Child\'s Vaccinations'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildVaccinationList(motherVaccinations, 'mother'),
            _buildVaccinationList(childVaccinations, 'child'),
          ],
        ),
      ),
    );
  }

  Widget _buildVaccinationList(List<VaccinationItem> items, String type) {
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: items.length,
      itemBuilder: (context, index) {
        final item = items[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 12),
          color: item.isCompleted ? Colors.grey[100] : null,
          child: Padding(
            padding: const EdgeInsets.all(8),
            child: Row(
              children: [
                Icon(
                  Icons.vaccines, // Use a vaccine icon
                  color:
                      item.isCompleted
                          ? Colors.grey
                          : Colors.green, // Color based on completion
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ShadCheckbox(
                    value: item.isCompleted,
                    onChanged: (value) async {
                      setState(() {
                        item.isCompleted = value;
                      });
                      await _saveVaccinationStatus();
                    },
                    label: Text(
                      item.name,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        decoration:
                            item.isCompleted
                                ? TextDecoration.lineThrough
                                : null,
                        color: item.isCompleted ? Colors.grey[600] : null,
                      ),
                    ),
                    sublabel: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          item.description,
                          style: TextStyle(
                            decoration:
                                item.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                            color: item.isCompleted ? Colors.grey[600] : null,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'When: ${item.timing}',
                          style: TextStyle(
                            color:
                                item.isCompleted
                                    ? Colors.grey[600]
                                    : Theme.of(context).primaryColor,
                            fontWeight: FontWeight.w500,
                            decoration:
                                item.isCompleted
                                    ? TextDecoration.lineThrough
                                    : null,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

// Add this class after VaccinationItem class
class VaccinationDate {
  final NepaliDateTime date;
  final List<VaccinationItem> vaccinations;

  VaccinationDate({required this.date, required this.vaccinations});
}

class TestsTab extends StatefulWidget {
  const TestsTab({super.key});

  @override
  State<TestsTab> createState() => _TestsTabState();
}

class _TestsTabState extends State<TestsTab> {
  NepaliDateTime? _lastPeriodDate;

  @override
  void initState() {
    super.initState();
    _loadTestStatus();
    _loadLastPeriodDate(); // Load last period date to calculate weeks
  }

  Future<void> _loadLastPeriodDate() async {
    final prefs = await SharedPreferences.getInstance();
    final dateStr = prefs.getString('lastPeriod');
    if (dateStr != null) {
      setState(() {
        _lastPeriodDate = NepaliDateTime.fromDateTime(DateTime.parse(dateStr));
      });
    }
  }

  Future<void> _loadTestStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final testData = prefs.getStringList('medicalTests');
    if (testData != null) {
      final decoded =
          testData.map((e) => json.decode(e) as Map<String, dynamic>).toList();
      for (var i = 0; i < prenatalTests.length; i++) {
        if (i < decoded.length) {
          prenatalTests[i].isCompleted = decoded[i]['isCompleted'];
        }
      }
    }
    if (mounted) setState(() {});
  }

  int _calculatePregnancyWeek() {
    if (_lastPeriodDate == null) return 0;

    final today = NepaliDateTime.now();
    final difference = today.difference(_lastPeriodDate!).inDays;

    if (difference < 0) return 0; // Before last period

    return (difference ~/ 7) + 1; // Calculate week number
  }

  @override
  Widget build(BuildContext context) {
    final currentWeek = _calculatePregnancyWeek();

    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: prenatalTests.length,
            itemBuilder: (context, index) {
              final test = prenatalTests[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                color:
                    test.isCompleted
                        ? const Color.fromARGB(255, 75, 221, 75)
                        : const Color.fromARGB(244, 143, 145, 144),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        test.type == 'Blood'
                            ? Icons.bloodtype
                            : Icons
                                .health_and_safety, // Different icons based on type
                        color:
                            test.isCompleted
                                ? Colors.grey
                                : Colors.red, // Color based on completion
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              test.name,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                decoration:
                                    test.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                color:
                                    test.isCompleted ? Colors.grey[600] : null,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              test.description,
                              style: TextStyle(
                                color:
                                    test.isCompleted ? Colors.grey[600] : null,
                                decoration:
                                    test.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'When: ${test.timing}',
                              style: TextStyle(
                                color:
                                    test.isCompleted
                                        ? Colors.grey[600]
                                        : Theme.of(context).primaryColor,
                                fontWeight: FontWeight.w500,
                                decoration:
                                    test.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ShadCheckbox(
                        value: test.isCompleted,
                        onChanged: (value) {
                          setState(() {
                            test.isCompleted = value ?? false;
                          });
                          _saveTestStatus();
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _saveTestStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final testData =
        prenatalTests
            .map(
              (test) => json.encode({
                'name': test.name,
                'isCompleted': test.isCompleted,
              }),
            )
            .toList();
    await prefs.setStringList('medicalTests', testData);
  }
}
