import 'package:flutter/material.dart';

class SubjectDetailScreen extends StatelessWidget {
  final String subjectId;
  final String subjectTitle;
  const SubjectDetailScreen({super.key, required this.subjectId, required this.subjectTitle});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(subjectTitle)),
      body: Center(
        child: Text('Notes & summaries for "$subjectTitle" will appear here', textAlign: TextAlign.center),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // TODO: open upload flow
        },
        child: const Icon(Icons.upload_file),
      ),
    );
  }
}
