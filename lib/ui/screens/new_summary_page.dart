import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:ai_knowledge_companion/models/summary_model.dart';
import 'package:ai_knowledge_companion/models/subject_resource_model.dart';
import 'package:http/http.dart' as http;

class NewSummaryPage extends StatefulWidget {
  final String subjectId;
  final String subjectName;

  const NewSummaryPage({Key? key, required this.subjectId, required this.subjectName}) : super(key: key);

  @override
  State<NewSummaryPage> createState() => _NewSummaryPageState();
}

class _NewSummaryPageState extends State<NewSummaryPage> {
  final TextEditingController _textController = TextEditingController();
  String? _summaryText;
  bool _isLoading = false;
  SubjectResource? _selectedResource;

  late Box<Summary> summaryBox;
  late Box<SubjectResource> resourceBox;

  @override
  void initState() {
    super.initState();
    summaryBox = Hive.box<Summary>('summaries');
    resourceBox = Hive.box<SubjectResource>('resources');
  }

  Future<void> _selectResourceDialog() async {
    final resources = resourceBox.values
        .where((r) => r.subjectId == widget.subjectId)
        .toList();

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Select Resource"),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: resources.length,
            itemBuilder: (_, index) {
              final res = resources[index];
              return ListTile(
                title: Text(res.name),
                onTap: () {
                  _selectedResource = res;
                  Navigator.pop(context);
                },
              );
            },
          ),
        ),
      ),
    );
  }

  /// Split text into chunks of max `chunkSize` words
  /// (Kept for fallback use, but not used in the current flow)
  // List<String> _splitIntoChunks(String text, int chunkSize) {
  //   final words = text.split(RegExp(r'\s+'));
  //   List<String> chunks = [];
  //   for (var i = 0; i < words.length; i += chunkSize) {
  //     final end = (i + chunkSize < words.length) ? i + chunkSize : words.length;
  //     chunks.add(words.sublist(i, end).join(' '));
  //   }
  //   return chunks;
  // }

  Future<String> _getSummaryFromHuggingFace(String text) async {
    const token = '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';
    // Use the model that is hosted and available
    final url = Uri.parse(
      'https://api-inference.huggingface.co/models/sshleifer/distilbart-cnn-12-6',
    );

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json',
      },
      body: jsonEncode({
        "inputs": text,
        "parameters": {
          "max_length": 200,
          "min_length": 50,
          "do_sample": false,
          "clean_up_tokenization_spaces": true,
        }
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      if (data is List && data.isNotEmpty && data[0]["summary_text"] != null) {
        return data[0]["summary_text"];
      } else {
        return data.toString();
      }
    } else {
      throw Exception('Failed to summarize text: ${response.body}');
    }
  }


  Future<void> _generateSummary() async {
    setState(() => _isLoading = true);

    String inputText = _textController.text;

    // If resource selected, read its content
    if (_selectedResource != null) {
      final file = File(_selectedResource!.path);
      inputText = await file.readAsString();
    }

    if (inputText.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No text or resource selected")),
      );
      setState(() => _isLoading = false);
      return;
    }

    try {
      // ✅ One-shot summarization (no chunking)
      final summaryResult = await _getSummaryFromHuggingFace(inputText);

      _summaryText = summaryResult;

      // Save to Hive
      final summary = Summary(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        subjectId: widget.subjectId,
        title: _selectedResource?.name ?? "Pasted Text Summary",
        summaryText: _summaryText!,
        createdAt: DateTime.now(),
      );
      await summaryBox.put(summary.id, summary);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error generating summary: $e")),
      );
    } finally {
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.subjectName} - New Summary"),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: _selectResourceDialog,
                    child: Text(_selectedResource == null
                        ? "Select Resource"
                        : _selectedResource!.name),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _generateSummary,
                    child: _isLoading
                        ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : const Text("Generate Summary"),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Expanded(
              child: SingleChildScrollView(
                child: _summaryText == null
                    ? TextField(
                  controller: _textController,
                  maxLines: null,
                  decoration: const InputDecoration(
                    border: OutlineInputBorder(),
                    hintText: "Paste text here to summarize",
                  ),
                )
                    : Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(_summaryText!),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
