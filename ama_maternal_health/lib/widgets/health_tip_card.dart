import 'package:flutter/material.dart';
import '../utils/theme.dart';
import 'package:flutter_tts/flutter_tts.dart';

class HealthTipCard extends StatefulWidget {
  const HealthTipCard({Key? key}) : super(key: key);

  @override
  State<HealthTipCard> createState() => _HealthTipCardState();
}

class _HealthTipCardState extends State<HealthTipCard> {
  final FlutterTts _flutterTts = FlutterTts();
  bool _isPlaying = false;
  bool _isPaused = false;

  Future<void> _speak(String text) async {
    setState(() {
      _isPlaying = true;
      _isPaused = false;
    });
    await _flutterTts.setLanguage('en-US');
    await _flutterTts.setPitch(1.0);
    await _flutterTts.speak(text);
    _flutterTts.setCompletionHandler(() {
      setState(() {
        _isPlaying = false;
        _isPaused = false;
      });
    });
    _flutterTts.setCancelHandler(() {
      setState(() {
        _isPlaying = false;
        _isPaused = false;
      });
    });
  }

  Future<void> _pause() async {
    await _flutterTts.pause();
    setState(() {
      _isPlaying = false;
      _isPaused = true;
    });
  }

  Future<void> _resume(String text) async {
    // flutter_tts does not support resume; play from the beginning
    await _speak(text);
  }

  Future<void> _stop() async {
    await _flutterTts.stop();
    setState(() {
      _isPlaying = false;
      _isPaused = false;
    });
  }

  @override
  void dispose() {
    _flutterTts.stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Sample health tips - in a real app, this would come from a database
    final tips = [
      {
        'title': 'Stay Hydrated',
        'content':
            'Drink at least 8-10 glasses of water daily during pregnancy to support increased blood volume and prevent dehydration.',
        'icon': Icons.water_drop,
        'color': AppTheme.infoBlue,
      },
      {
        'title': 'Take Prenatal Vitamins',
        'content':
            'Ensure you\'re taking folic acid and other essential vitamins to support your baby\'s development.',
        'icon': Icons.medication,
        'color': AppTheme.successGreen,
      },
      {
        'title': 'Get Regular Exercise',
        'content':
            'Light exercise like walking or prenatal yoga can help reduce pregnancy discomfort and prepare for labor.',
        'icon': Icons.directions_walk,
        'color': AppTheme.warningOrange,
      },
      {
        'title': 'Monitor Baby Movements',
        'content':
            'After 28 weeks, track your baby\'s movements. Contact your healthcare provider if you notice decreased activity.',
        'icon': Icons.child_care,
        'color': AppTheme.deepViolet,
      },
    ];

    final randomTip = tips[DateTime.now().day % tips.length];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 50,
                height: 50,
                decoration: BoxDecoration(
                  color: (randomTip['color'] as Color).withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  randomTip['icon'] as IconData,
                  color: randomTip['color'] as Color,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Text(
                  randomTip['title'] as String,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.darkViolet,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              if (!_isPlaying && !_isPaused) ...[
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => _speak(randomTip['content'] as String),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (randomTip['color'] as Color).withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.volume_up,
                        color: randomTip['color'] as Color,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ] else if (_isPlaying) ...[
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: _pause,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (randomTip['color'] as Color).withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.pause,
                        color: randomTip['color'] as Color,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: _stop,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (randomTip['color'] as Color).withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.stop,
                        color: randomTip['color'] as Color,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ] else if (_isPaused) ...[
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: () => _speak(randomTip['content'] as String),
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (randomTip['color'] as Color).withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.play_arrow,
                        color: randomTip['color'] as Color,
                        size: 24,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(24),
                    onTap: _stop,
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: (randomTip['color'] as Color).withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.stop,
                        color: randomTip['color'] as Color,
                        size: 24,
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 16),
          Text(
            randomTip['content'] as String,
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[700],
              height: 1.5,
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: (randomTip['color'] as Color).withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              'Daily Tip',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: randomTip['color'] as Color,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
