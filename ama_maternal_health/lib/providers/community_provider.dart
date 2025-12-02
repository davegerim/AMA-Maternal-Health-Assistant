import 'package:flutter/foundation.dart';

class CommunityMessage {
  final String id;
  final String senderName;
  final String message;
  final DateTime timestamp;
  final bool isAnonymous;

  CommunityMessage({
    required this.id,
    required this.senderName,
    required this.message,
    required this.timestamp,
    this.isAnonymous = false,
  });
}

class CommunityProvider with ChangeNotifier {
  List<Map<String, dynamic>> _posts = [];
  List<Map<String, dynamic>> _groups = [];
  List<CommunityMessage> _messages = [];

  List<Map<String, dynamic>> get posts => _posts;
  List<Map<String, dynamic>> get groups => _groups;
  List<CommunityMessage> get messages => _messages;

  void addPost(Map<String, dynamic> post) {
    _posts.insert(0, post);
    notifyListeners();
  }

  void joinGroup(Map<String, dynamic> group) {
    _groups.add(group);
    notifyListeners();
  }

  void sendMessage(String content, {bool isAnonymous = false}) {
    final message = CommunityMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      senderName: isAnonymous ? 'Anonymous' : 'You',
      message: content,
      timestamp: DateTime.now(),
      isAnonymous: isAnonymous,
    );
    _messages.add(message);
    notifyListeners();
  }

  void loadSampleData() {
    _posts = [
      {
        'id': '1',
        'author': 'Sarah M.',
        'content': 'Just had my 20-week ultrasound! Everything looks great!',
        'timestamp': DateTime.now().subtract(const Duration(hours: 2)),
        'likes': 15,
        'comments': 3,
      },
      {
        'id': '2',
        'author': 'Dr. Amina',
        'content':
            'Remember to take your prenatal vitamins daily. Folic acid is especially important in the first trimester.',
        'timestamp': DateTime.now().subtract(const Duration(hours: 5)),
        'likes': 28,
        'comments': 7,
      },
    ];

    _groups = [
      {
        'id': '1',
        'name': 'First Time Mothers',
        'members': 245,
        'description': 'Support group for first-time expecting mothers',
      },
      {
        'id': '2',
        'name': 'Healthy Pregnancy Tips',
        'members': 189,
        'description': 'Share and learn about maintaining a healthy pregnancy',
      },
    ];

    notifyListeners();
  }
}
