import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:http/http.dart' as http;

import 'package:ai_knowledge_companion/models/summary_model.dart';
import 'package:ai_knowledge_companion/models/subject_resource_model.dart';
import 'package:ai_knowledge_companion/models/qa_chat_message.dart'; // ✅ updated import

class QAScreen extends StatefulWidget {
  final String subjectId;
  final String subjectName;

  const QAScreen({
    Key? key,
    required this.subjectId,
    required this.subjectName,
  }) : super(key: key);

  @override
  _QAScreenState createState() => _QAScreenState();
}

class _QAScreenState extends State<QAScreen> {
  final TextEditingController _controller = TextEditingController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isLoading = false;

  late Box<Summary> summaryBox;
  late Box<SubjectResource> resourceBox;
  late Box<QAChatMessage> qaBox;

  @override
  void initState() {
    super.initState();
    summaryBox = Hive.box<Summary>('summaries');
    resourceBox = Hive.box<SubjectResource>('resources');
    qaBox = Hive.box<QAChatMessage>('qa_history');

    // Load past chat for this subject
    final history = qaBox.values
        .where((qa) => qa.subjectId == widget.subjectId)
        .toList();
    setState(() {
      for (var qa in history) {
        _messages.add({"role": "user", "text": qa.content, "fromHive": true});
        if (qa.role == "bot") {
          _messages.add({"role": "bot", "text": qa.content, "fromHive": true});
        }
      }
    });
  }

  /// Build context from resources, summaries, and past QA
  String _buildContext() {
    final buffer = StringBuffer();
    buffer.writeln("Subject: ${widget.subjectName}");

    // Add summaries
    final summaries =
    summaryBox.values.where((s) => s.subjectId == widget.subjectId).toList();
    if (summaries.isNotEmpty) {
      buffer.writeln("\nSummaries:");
      for (var s in summaries) {
        buffer.writeln("- ${s.summaryText}");
      }
    }

    // Add resources
    final resources =
    resourceBox.values.where((r) => r.subjectId == widget.subjectId).toList();
    if (resources.isNotEmpty) {
      buffer.writeln("\nResources:");
      for (var r in resources) {
        buffer.writeln("- ${r.name}");
      }
    }

    // Add recent QA
    final history = qaBox.values
        .where((qa) => qa.subjectId == widget.subjectId)
        .take(5)
        .toList();
    if (history.isNotEmpty) {
      buffer.writeln("\nPrevious Q&A:");
      for (var qa in history) {
        buffer.writeln("Q (${qa.createdAt}): ${qa.content}");
      }
    }

    return buffer.toString();
  }

  Future<String?> _getAnswer(String question) async {
    try {
      final context = _buildContext();
      final input = """
Context:
$context

Question: $question
Answer fully but concisely:
""";

      final response = await http.post(
        Uri.parse(
            "https://api-inference.huggingface.co/models/google/flan-t5-base"), // ✅ using flan-t5
        headers: {
          "Authorization": "Bearer YOUR_HF_API_TOKEN",
          "Content-Type": "application/json",
        },
        body: json.encode({"inputs": input}),
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        if (data is List &&
            data.isNotEmpty &&
            data[0]["generated_text"] != null) {
          return data[0]["generated_text"];
        } else if (data is Map && data.containsKey("generated_text")) {
          return data["generated_text"];
        }
      }
      return null;
    } catch (e) {
      print("Error fetching answer: $e");
      return null;
    }
  }

  void _sendMessage() async {
    if (_controller.text.trim().isEmpty) return;

    final question = _controller.text.trim();
    _controller.clear();

    setState(() {
      _messages.add({"role": "user", "text": question});
      _isLoading = true;
    });

    final answer = await _getAnswer(question);

    setState(() {
      _isLoading = false;
    });

    if (answer != null) {
      setState(() {
        _messages.add({"role": "bot", "text": answer});
      });

      // ✅ Save both question & answer in Hive
      final questionMsg = QAChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString() + "_q",
        subjectId: widget.subjectId,
        role: "user",
        content: question,
        createdAt: DateTime.now(),
      );
      final answerMsg = QAChatMessage(
        id: DateTime.now().millisecondsSinceEpoch.toString() + "_a",
        subjectId: widget.subjectId,
        role: "bot",
        content: answer,
        createdAt: DateTime.now(),
      );

      await qaBox.put(questionMsg.id, questionMsg);
      await qaBox.put(answerMsg.id, answerMsg);
    } else {
      // Show error message in chat but don’t save
      setState(() {
        _messages.add({
          "role": "error",
          "text": "⚠️ Sorry, I couldn’t generate a response. Try again."
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subjectName),
        backgroundColor: Colors.blueAccent,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final isUser = msg["role"] == "user";
                final isError = msg["role"] == "error";

                return Align(
                  alignment:
                  isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin:
                    const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: isUser
                          ? Colors.yellow[700]
                          : isError
                          ? Colors.red[200]
                          : Colors.grey[300],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      msg["text"],
                      style: TextStyle(
                        color: isUser
                            ? Colors.black
                            : isError
                            ? Colors.red[900]
                            : Colors.black87,
                        fontWeight:
                        isUser ? FontWeight.bold : FontWeight.normal,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isLoading) const LinearProgressIndicator(),
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _controller,
                    decoration: const InputDecoration(
                      hintText: "Ask a question...",
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: Colors.blueAccent),
                  onPressed: _sendMessage,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
