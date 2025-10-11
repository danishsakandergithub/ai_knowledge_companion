import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:http/http.dart' as http;

import '../../models/summary_model.dart';
import 'new_summary_page.dart';

class SummaryPage extends StatefulWidget {
  final String subjectId;
  final String subjectName;

  const SummaryPage({
    Key? key,
    required this.subjectId,
    required this.subjectName,
  }) : super(key: key);

  @override
  State<SummaryPage> createState() => _SummaryPageState();
}

class _SummaryPageState extends State<SummaryPage> {
  final supabase = Supabase.instance.client;
  List<Summary> _summaries = [];
  bool _isLoading = true;
  RealtimeChannel? _summaryChannel;

  @override
  void initState() {
    super.initState();
    _loadSummaries();
    _listenToRealtimeChanges();
  }

  @override
  void dispose() {
    _summaryChannel?.unsubscribe();
    super.dispose();
  }

  /// Load summaries from Supabase
  Future<void> _loadSummaries() async {
    setState(() => _isLoading = true);

    try {
      final response = await supabase
          .from('summaries')
          .select()
          .eq('subject_id', widget.subjectId)
          .order('created_at', ascending: false);

      if (response is List) {
        final List<Summary> fetchedSummaries =
        response.map((data) => Summary.fromMap(data)).toList();

        // ✅ No filtering on filePath (always trust file_url)
        setState(() {
          _summaries = fetchedSummaries;
          _isLoading = false;
        });
      } else {
        setState(() => _isLoading = false);
      }
    } catch (e) {
      print("Error loading summaries: $e");
      setState(() => _isLoading = false);
    }
  }

  /// Listen for realtime DB changes
  void _listenToRealtimeChanges() {
    _summaryChannel = supabase.channel('summaries-changes');

    _summaryChannel!.onPostgresChanges(
      event: PostgresChangeEvent.all,
      schema: 'public',
      table: 'summaries',
      callback: (payload) async {
        await _loadSummaries();
      },
    );

    _summaryChannel!.subscribe();
  }

  /// Load file contents from Supabase or URL
  Future<String> _loadSummaryFromSupabase(Summary summary) async {
    try {
      const bucket = 'files';
      final fileName = Uri.parse(summary.fileUrl).pathSegments.last;
      final path = 'summaries/$fileName';

      // Try download from storage
      final bytes = await supabase.storage.from(bucket).download(path);
      if (bytes.isNotEmpty) return String.fromCharCodes(bytes);

      // Fallback to public URL
      final httpResp = await http.get(Uri.parse(summary.fileUrl));
      if (httpResp.statusCode == 200) return httpResp.body;

      return 'Error loading summary (not found)';
    } on StorageException catch (e) {
      try {
        final httpResp = await http.get(Uri.parse(summary.fileUrl));
        if (httpResp.statusCode == 200) return httpResp.body;
      } catch (_) {}
      return 'Error loading summary: ${e.message}';
    } catch (e) {
      return 'Error loading summary: $e';
    }
  }

  Future<void> _deleteSummary(Summary summary) async {
    try {
      await supabase.from('summaries').delete().eq('id', summary.id);

      const bucket = 'files';
      final fileName = Uri.parse(summary.fileUrl).pathSegments.last;
      final path = 'summaries/$fileName';

      await supabase.storage.from(bucket).remove([path]);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Summary deleted successfully")),
      );

      await _loadSummaries();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error deleting summary: $e")),
      );
    }
  }

  void _showSummaryDialog(Summary summary) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(summary.title),
        content: FutureBuilder<String>(
          future: _loadSummaryFromSupabase(summary),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const SizedBox(
                height: 100,
                child: Center(child: CircularProgressIndicator()),
              );
            }
            if (snapshot.hasError) {
              return Text("Error loading summary: ${snapshot.error}");
            }
            return SizedBox(
              width: double.maxFinite,
              child: SingleChildScrollView(
                child: Text(snapshot.data ?? "No content available"),
              ),
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Close"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.subjectName} Summaries"),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _summaries.isEmpty
          ? const Center(
        child: Text(
          "No summaries yet. Tap + to create one.",
          style: TextStyle(fontSize: 16),
        ),
      )
          : RefreshIndicator(
        onRefresh: _loadSummaries,
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: _summaries.length,
          itemBuilder: (context, index) {
            final summary = _summaries[index];
            return Card(
              margin: const EdgeInsets.symmetric(vertical: 6),
              child: ListTile(
                title: Text(
                  summary.title,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                subtitle: summary.textPreview != null
                    ? Text(
                  summary.textPreview!,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                )
                    : null,
                trailing: IconButton(
                  icon: const Icon(Icons.delete,
                      color: Colors.redAccent),
                  onPressed: () => _deleteSummary(summary),
                ),
                onTap: () => _showSummaryDialog(summary),
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NewSummaryPage(
                subjectId: widget.subjectId,
                subjectName: widget.subjectName,
              ),
            ),
          );
          await _loadSummaries();
        },
      ),
    );
  }
}
