import 'package:ai_knowledge_companion/ui/screens/qa_chat_screen.dart';
import 'package:flutter/material.dart';
import 'package:ai_knowledge_companion/ui/screens/resource_manager_screen.dart';
import 'package:ai_knowledge_companion/ui/screens/summary_page.dart'; // Import SummaryPage

class SubjectHubPage extends StatelessWidget {
  final String subjectId;
  final String subjectName;

  const SubjectHubPage({
    Key? key,
    required this.subjectId,
    required this.subjectName,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final tiles = [
      {
        'title': 'Resources',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => ResourceManager(
                subjectId: subjectId,
                subjectName: subjectName,
              ),
            ),
          );
        },
      },
      {
        'title': 'AI Summarization',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => SummaryPage(
                subjectId: subjectId,
                subjectName: subjectName,
              ),
            ),
          );
        },
      },
      {
        'title': 'Q/A Bot ',
        'onTap': () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => QAScreen(
                subjectId: subjectId,
                subjectName: subjectName,
              ),
            ),
          );
        },
      },
      {
        'title': 'AI Coach Quiz',
        'onTap': () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('AI Coach Quiz coming soon!')),
          );
        },
      },
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('$subjectName Hub'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(12),
        itemCount: tiles.length,
        itemBuilder: (context, index) {
          final tile = tiles[index];
          return Card(
            elevation: 4,
            margin: const EdgeInsets.symmetric(vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            child: ListTile(
              title: Text(
                tile['title'] as String,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
              ),
              onTap: tile['onTap'] as void Function(),
            ),
          );
        },
      ),
    );
  }
}
