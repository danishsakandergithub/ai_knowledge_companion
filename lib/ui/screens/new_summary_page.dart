import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../core/app_color.dart';

class NewSummaryPage extends StatefulWidget {
  final String subjectId;
  final String subjectName;

  const NewSummaryPage({
    Key? key,
    required this.subjectId,
    required this.subjectName,
  }) : super(key: key);

  @override
  State<NewSummaryPage> createState() => _NewSummaryPageState();
}

class _NewSummaryPageState extends State<NewSummaryPage> {
  final TextEditingController _textController = TextEditingController();
  String? _summaryText;
  bool _isLoading = false;

  final supabase = Supabase.instance.client;

  /// HuggingFace API call
  Future<String> _getSummaryFromHuggingFace(String inputText) async {
    const token = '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'; // 🔒 Replace with your own
    final url = Uri.parse(
        'https://api-inference.huggingface.co/models/sshleifer/distilbart-cnn-12-6');

    final response = await http.post(
      url,
      headers: {
        'Authorization': 'Bearer $token',
        'Content-Type': 'application/json'
      },
      body: jsonEncode({
        "inputs": inputText,
        "parameters": {"max_length": 500, "min_length": 50, "do_sample": false}
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);

      if (data is List && data.isNotEmpty && data[0]['summary_text'] != null) {
        return data[0]['summary_text'];
      } else if (data is Map && data['summary_text'] != null) {
        return data['summary_text'];
      } else {
        return "No summary generated.";
      }
    } else {
      throw Exception("Failed: ${response.statusCode} ${response.body}");
    }
  }

  /// Split text into chunks
  List<String> _chunkText(String text, {int chunkSize = 2000}) {
    List<String> chunks = [];
    for (int i = 0; i < text.length; i += chunkSize) {
      int end = (i + chunkSize < text.length) ? i + chunkSize : text.length;
      chunks.add(text.substring(i, end));
    }
    return chunks;
  }

  /// Generate summary from pasted text with chunking
  Future<void> _generateTextSummary() async {
    final inputText = _textController.text.trim();

    if (inputText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please enter text to summarize")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final chunks = _chunkText(inputText);
      String combinedSummary = "";

      for (String chunk in chunks) {
        final summary = await _getSummaryFromHuggingFace(chunk);
        combinedSummary += summary + "\n\n";
      }

      if (!mounted) return;
      setState(() => _summaryText = combinedSummary.trim());
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error generating summary: $e")),
      );
    } finally {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  /// Save summary to Supabase
  Future<void> _saveSummary() async {
    if (_summaryText == null || _summaryText!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("No summary to save")),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final fileName =
          'summaries/${widget.subjectId}_${DateTime.now().millisecondsSinceEpoch}.txt';
      final bytes = Uint8List.fromList(utf8.encode(_summaryText!));

      await supabase.storage
          .from('files')
          .uploadBinary(fileName, bytes, fileOptions: const FileOptions(upsert: true));

      final fileUrl = supabase.storage.from('files').getPublicUrl(fileName);

      await supabase.from('summaries').insert({
        'subject_id': widget.subjectId,
        'subject_name': widget.subjectName,
        'title': 'Text Summary - ${DateTime.now().toString().substring(0, 16)}',
        'file_url': fileUrl,
        'text_preview': _summaryText!.length > 100
            ? '${_summaryText!.substring(0, 100)}...'
            : _summaryText!,
        'summary_type': 'text',
        'created_at': DateTime.now().toUtc().toIso8601String(),
      });

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Summary saved successfully!")),
      );

      setState(() {
        _textController.clear();
        _summaryText = null;
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error saving summary: $e")),
      );
    } finally {
      if (!mounted) return;
      setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.subjectName} - New Summary"),
        backgroundColor: AppColors.appBar,
      ),
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextField(
              controller: _textController,
              maxLines: 6,
              decoration: const InputDecoration(
                hintText: "Paste or type text here...",
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: _isLoading ? null : _generateTextSummary,
              child: const Text("Summarize Text"),
            ),
            const SizedBox(height: 20),
            if (_isLoading) const CircularProgressIndicator(),
            if (_summaryText != null && !_isLoading)
              Expanded(
                child: SingleChildScrollView(
                  child: Card(
                    color: Colors.grey[800],
                    child: Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: Text(_summaryText!),
                    ),
                  ),
                ),
              ),
            const SizedBox(height: 10),
            if (_summaryText != null && !_isLoading)
              ElevatedButton(
                onPressed: _saveSummary,
                child: const Text("Save Summary"),
              ),
          ],
        ),
      ),
    );
  }
}
