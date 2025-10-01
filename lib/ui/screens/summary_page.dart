import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../models/summary_model.dart';
import '../../models/subject_resource_model.dart';
import 'new_summary_page.dart';

class SummaryPage extends StatefulWidget {
  final String subjectId;
  final String subjectName;

  const SummaryPage({Key? key, required this.subjectId, required this.subjectName}) : super(key: key);

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  late Box<Summary> summaryBox;

  @override
  void initState() {
    super.initState();
    summaryBox = Hive.box<Summary>('summaries');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.subjectName} Summaries"),
      ),
      body: ValueListenableBuilder(
        valueListenable: summaryBox.listenable(),
        builder: (context, Box<Summary> box, _) {
          final summaries = box.values
              .where((s) => s.subjectId == widget.subjectId)
              .toList()
            ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

          if (summaries.isEmpty) {
            return const Center(child: Text("No summaries yet. Tap + to create one."));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: summaries.length,
            itemBuilder: (context, index) {
              final summary = summaries[index];
              return Card(
                margin: const EdgeInsets.symmetric(vertical: 6),
                child: ListTile(
                  title: Text(summary.title),
                  subtitle: Text(
                    summary.summaryText,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      box.delete(summary.id);
                    },
                  ),
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => AlertDialog(
                        title: Text(summary.title),
                        content: SingleChildScrollView(
                          child: Text(summary.summaryText),
                        ),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text("Close")),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => NewSummaryPage(
                subjectId: widget.subjectId,
                subjectName: widget.subjectName,
              ),
            ),
          );
          // No need for setState, ValueListenableBuilder handles refresh
        },
      ),
    );
  }
}
