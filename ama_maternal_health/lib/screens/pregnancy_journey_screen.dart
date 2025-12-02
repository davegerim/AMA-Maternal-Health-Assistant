import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/pregnancy_provider.dart';
import '../utils/theme.dart';

class PregnancyJourneyScreen extends StatefulWidget {
  const PregnancyJourneyScreen({Key? key}) : super(key: key);

  @override
  State<PregnancyJourneyScreen> createState() => _PregnancyJourneyScreenState();
}

class _PregnancyJourneyScreenState extends State<PregnancyJourneyScreen> {
  bool _firstTrimesterExpanded = false;
  bool _secondTrimesterExpanded = false;
  bool _thirdTrimesterExpanded = false;

  void _expandTrimester(int trimester) {
    setState(() {
      _firstTrimesterExpanded =
          trimester == 1 ? !_firstTrimesterExpanded : false;
      _secondTrimesterExpanded =
          trimester == 2 ? !_secondTrimesterExpanded : false;
      _thirdTrimesterExpanded =
          trimester == 3 ? !_thirdTrimesterExpanded : false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pregnancy Journey'),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Consumer<PregnancyProvider>(
        builder: (context, pregnancyProvider, child) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Journey Overview
                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    gradient: AppTheme.sunsetGradient,
                    borderRadius: BorderRadius.circular(25),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Your Beautiful Journey',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        'Week ${pregnancyProvider.currentWeek} of 40',
                        style: const TextStyle(
                          fontSize: 18,
                          color: Colors.white,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        pregnancyProvider.currentTrimester,
                        style: TextStyle(
                          fontSize: 16,
                          color: Colors.white.withOpacity(0.9),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                // Timeline
                const Text(
                  'Pregnancy Timeline',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkTeal,
                  ),
                ),

                const SizedBox(height: 20),

                _buildTimelineItem(
                  week: '1-12',
                  title: 'First Trimester',
                  description: 'Baby\'s organs are forming',
                  isCompleted: pregnancyProvider.currentWeek > 12,
                  isCurrent: pregnancyProvider.currentWeek <= 12,
                  isExpandable: true,
                  expanded: _firstTrimesterExpanded,
                  onExpandToggle: () => _expandTrimester(1),
                  expandedContent:
                      _firstTrimesterExpanded ? _FirstTrimesterDetails() : null,
                ),

                _buildTimelineItem(
                  week: '13-27',
                  title: 'Second Trimester',
                  description: 'Baby is growing rapidly',
                  isCompleted: pregnancyProvider.currentWeek > 27,
                  isCurrent: pregnancyProvider.currentWeek > 12 &&
                      pregnancyProvider.currentWeek <= 27,
                  isExpandable: true,
                  expanded: _secondTrimesterExpanded,
                  onExpandToggle: () => _expandTrimester(2),
                  expandedContent: _secondTrimesterExpanded
                      ? _SecondTrimesterDetails()
                      : null,
                  customColor: AppTheme.successGreen.withOpacity(0.08),
                  customBorder: AppTheme.successGreen,
                  customIconColor: AppTheme.successGreen,
                ),

                _buildTimelineItem(
                  week: '28-40',
                  title: 'Third Trimester',
                  description: 'Preparing for birth',
                  isCompleted: false,
                  isCurrent: pregnancyProvider.currentWeek > 27,
                  isExpandable: true,
                  expanded: _thirdTrimesterExpanded,
                  onExpandToggle: () => _expandTrimester(3),
                  expandedContent:
                      _thirdTrimesterExpanded ? _ThirdTrimesterDetails() : null,
                  customColor: Colors.orange.withOpacity(0.08),
                  customBorder: Colors.orange,
                  customIconColor: Colors.orange,
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTimelineItem({
    required String week,
    required String title,
    required String description,
    required bool isCompleted,
    required bool isCurrent,
    bool isExpandable = false,
    bool expanded = false,
    VoidCallback? onExpandToggle,
    Widget? expandedContent,
    Color? customColor,
    Color? customBorder,
    Color? customIconColor,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Timeline indicator
          Column(
            children: [
              Container(
                width: 20,
                height: 20,
                decoration: BoxDecoration(
                  color: isCompleted
                      ? AppTheme.successGreen
                      : isCurrent
                          ? AppTheme.primaryTeal
                          : Colors.grey.shade300,
                  shape: BoxShape.circle,
                ),
                child: isCompleted
                    ? const Icon(Icons.check, color: Colors.white, size: 12)
                    : null,
              ),
              Container(
                width: 2,
                height: 60,
                color: Colors.grey.shade300,
              ),
            ],
          ),

          const SizedBox(width: 20),

          // Content
          Expanded(
            child: GestureDetector(
              onTap: isExpandable ? onExpandToggle : null,
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                curve: Curves.easeInOut,
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: expanded
                      ? (customColor ??
                          (isCurrent
                              ? AppTheme.primaryTeal.withOpacity(0.1)
                              : Colors.white))
                      : (isCurrent
                          ? AppTheme.primaryTeal.withOpacity(0.1)
                          : Colors.white),
                  borderRadius: BorderRadius.circular(15),
                  border: Border.all(
                    color: expanded
                        ? (customBorder ??
                            (isCurrent
                                ? AppTheme.primaryTeal
                                : Colors.grey.shade200))
                        : (isCurrent
                            ? AppTheme.primaryTeal
                            : Colors.grey.shade200),
                  ),
                  boxShadow: expanded
                      ? [
                          BoxShadow(
                            color: (customBorder ?? AppTheme.primaryTeal)
                                .withOpacity(0.08),
                            blurRadius: 12,
                            offset: const Offset(0, 4),
                          ),
                        ]
                      : [],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          'Week $week',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w500,
                            color: expanded
                                ? (customIconColor ??
                                    (isCurrent
                                        ? AppTheme.primaryTeal
                                        : Colors.grey[600]))
                                : (isCurrent
                                    ? AppTheme.primaryTeal
                                    : Colors.grey[600]),
                          ),
                        ),
                        if (isCurrent) ...[
                          const SizedBox(width: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 2),
                            decoration: BoxDecoration(
                              color: AppTheme.primaryTeal,
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: const Text(
                              'Current',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                        if (isExpandable) ...[
                          const Spacer(),
                          Icon(
                            expanded ? Icons.expand_less : Icons.expand_more,
                            color: expanded
                                ? (customIconColor ?? AppTheme.primaryTeal)
                                : (customIconColor ?? AppTheme.primaryTeal),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 5),
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.darkTeal,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      description,
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[600],
                      ),
                    ),
                    if (expanded && expandedContent != null) ...[
                      const SizedBox(height: 16),
                      expandedContent,
                    ],
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FirstTrimesterDetails extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DetailRow(
          icon: Icons.info_outline,
          text: 'Early Signs and Symptoms',
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 34.0),
          child: Text(
            '• Missed period\n• Tender, swollen breasts\n• Nausea or vomiting (morning sickness)\n• Frequent urination\n• Extreme fatigue\n• Mood swings\n• Food cravings or aversions\n• Mild headaches, heartburn, constipation, and mild pelvic discomfort\n\nThese symptoms are normal, but every pregnancy is unique. Some women may experience only a few, or none at all.',
            style: TextStyle(fontSize: 14, color: Colors.grey[800]),
          ),
        ),
        const SizedBox(height: 16),
        _DetailRow(
          icon: Icons.warning_amber_rounded,
          text: 'Warning Signs: When to Seek Help',
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 34.0),
          child: Text(
            'Contact your doctor immediately if you experience:\n• Vaginal bleeding or spotting\n• Severe abdominal pain or cramping\n• Persistent or severe nausea and vomiting (can’t keep fluids down)\n• High fever (over 38°C/100°F)\n• Painful urination or foul-smelling discharge\n• Severe dizziness or fainting\n\nMild symptoms are common, but severe or sudden changes should always be checked by a healthcare provider.',
            style: TextStyle(fontSize: 14, color: Colors.grey[800]),
          ),
        ),
        const SizedBox(height: 16),
        _DetailRow(
          icon: Icons.local_hospital,
          text: 'First ANC (Antenatal Care) Visit',
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 34.0),
          child: Text(
            'Your first prenatal visit should happen as soon as you know you’re pregnant.\n\nWhat to expect:\n• Medical history review and physical exam\n• Blood and urine tests\n• Ultrasound to confirm pregnancy and estimate due date\n• Discussion of prenatal vitamins (especially folic acid)\n• Screening for infections and risk factors\n\nEarly and regular ANC visits help ensure the health of both mother and baby.',
            style: TextStyle(fontSize: 14, color: Colors.grey[800]),
          ),
        ),
        const SizedBox(height: 16),
        _DetailRow(
          icon: Icons.restaurant,
          text: 'Diet and Rest Tips',
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 34.0),
          child: Text(
            'Diet:\n• Eat a balanced diet rich in fruits, vegetables, whole grains, lean proteins, and dairy\n• Take prenatal vitamins with folic acid and iron\n• Drink plenty of water\n• Avoid raw/undercooked meats, unpasteurized dairy, and high-mercury fish\n• Limit caffeine and avoid alcohol, smoking, and drugs\n\nRest:\n• Listen to your body—rest when tired\n• Short naps can help with fatigue\n• Gentle exercise (like walking) is beneficial if approved by your doctor\n\nSmall, frequent meals can help with nausea. Wearing a comfortable bra can ease breast tenderness.',
            style: TextStyle(fontSize: 14, color: Colors.grey[800]),
          ),
        ),
      ],
    );
  }
}

class _SecondTrimesterDetails extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DetailRow(
          icon: Icons.check_circle_outline,
          text: 'Weekly Check-In',
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 34.0),
          child: Text(
            'At each visit, your provider may ask: “Any headaches, swelling, or blurred vision?” These can be signs of high blood pressure or preeclampsia. Always mention if you notice these symptoms between visits.',
            style: TextStyle(fontSize: 14, color: Colors.grey[800]),
          ),
        ),
        const SizedBox(height: 16),
        _DetailRow(
          icon: Icons.warning,
          text: 'Danger Sign Detection',
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 34.0),
          child: Text(
            'Be alert for warning signs: severe headache, sudden swelling (especially in face/hands), vision changes, severe abdominal pain, heavy bleeding, or reduced baby movement. Report these to your healthcare provider immediately.',
            style: TextStyle(fontSize: 14, color: Colors.grey[800]),
          ),
        ),
        const SizedBox(height: 16),
        _DetailRow(
          icon: Icons.medication,
          text: 'Iron & Folic Acid Reminders',
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 34.0),
          child: Text(
            'Continue taking your prenatal vitamins, especially iron and folic acid, to support your baby’s growth and prevent anemia. If you forget doses or have side effects, talk to your provider for advice.',
            style: TextStyle(fontSize: 14, color: Colors.grey[800]),
          ),
        ),
        const SizedBox(height: 16),
        _DetailRow(
          icon: Icons.directions_walk,
          text: 'Movement Tracking Starts',
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 34.0),
          child: Text(
            'You may start to feel your baby move ("quickening") between 16–25 weeks. Movements may feel like flutters or gentle kicks. Noticing regular movement is a good sign of your baby’s health. If you notice a decrease in movement later in pregnancy, contact your provider.',
            style: TextStyle(fontSize: 14, color: Colors.grey[800]),
          ),
        ),
      ],
    );
  }
}

class _ThirdTrimesterDetails extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _DetailRow(
          icon: Icons.warning_amber_rounded,
          text: 'Increased Danger Sign Alerts',
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 34.0),
          child: Text(
            'Be extra alert for warning signs: high blood pressure, severe headache, sudden swelling (face/hands), blurred vision, leaking fluid, heavy bleeding, or a major decrease in baby movement. These can signal serious complications—contact your provider immediately if they occur.',
            style: TextStyle(fontSize: 14, color: Colors.grey[800]),
          ),
        ),
        const SizedBox(height: 16),
        _DetailRow(
          icon: Icons.person_search,
          text: 'Predicts Need for Skilled Birth Assistance',
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 34.0),
          child: Text(
            'Your provider will assess your health, baby’s position, and any risk factors to determine if you may need skilled birth assistance (such as a doctor, midwife, or hospital delivery). This helps ensure a safe birth for you and your baby.',
            style: TextStyle(fontSize: 14, color: Colors.grey[800]),
          ),
        ),
        const SizedBox(height: 16),
        _DetailRow(
          icon: Icons.checklist,
          text: 'Delivery Checklist',
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 34.0),
          child: Text(
            '''Prepare for delivery by:
• Packing your hospital bag (ID, insurance, clothes, baby items)
• Finalizing your birth plan
• Arranging transportation
• Installing a car seat
• Choosing a pediatrician
• Preparing your home for the baby
• Knowing when to call or go to the hospital (labor signs, water breaking, etc.)''',
            style: TextStyle(fontSize: 14, color: Colors.grey[800]),
          ),
        ),
        const SizedBox(height: 16),
        _DetailRow(
          icon: Icons.local_hospital,
          text: 'Referral Alert for Complications',
        ),
        const SizedBox(height: 6),
        Padding(
          padding: const EdgeInsets.only(left: 34.0),
          child: Text(
            'If any complication is detected (such as preeclampsia, abnormal bleeding, or baby in distress), your provider will refer you to the appropriate level of care or hospital for specialized support. Early referral can save lives—never delay seeking help if you’re concerned.',
            style: TextStyle(fontSize: 14, color: Colors.grey[800]),
          ),
        ),
      ],
    );
  }
}

class _DetailRow extends StatelessWidget {
  final IconData icon;
  final String text;
  const _DetailRow({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, color: AppTheme.primaryTeal, size: 22),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 15,
              color: AppTheme.darkTeal,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}
