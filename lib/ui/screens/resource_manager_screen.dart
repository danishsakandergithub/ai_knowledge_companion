import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import '../../core/app_theme.dart';
import '../../core/app_color.dart';
import '../../models/subject_resource_model.dart';

class ResourceManager extends StatefulWidget {
  final String subjectId;
  final String subjectName;

  const ResourceManager({
    Key? key,
    required this.subjectId,
    required this.subjectName,
  }) : super(key: key);

  @override
  State<ResourceManager> createState() => _ResourceManagerState();
}

class _ResourceManagerState extends State<ResourceManager> {
  final supabase = Supabase.instance.client;
  bool _isUploading = false;
  bool _isSyncing = false;

  @override
  void initState() {
    super.initState();
    _syncWithStorage(); // initial sync on load
  }

  /// 🧠 Sync resources table with actual Supabase Storage contents
  Future<void> _syncWithStorage() async {
    if (_isSyncing) return;
    setState(() => _isSyncing = true);
    try {
      final prefix = 'resources/${widget.subjectId}/';
      final storageFiles =
      await supabase.storage.from('files').list(path: prefix);

      final fileNames = storageFiles.map((f) => f.name).toSet();

      // Fetch all resources for this subject
      final dbResources = await supabase
          .from('resources')
          .select()
          .eq('subject_id', widget.subjectId);

      // Delete database rows whose file no longer exists in bucket
      for (var res in dbResources) {
        final url = res['file_url'] ?? '';
        final match = RegExp(r'resources/[^/]+/([^/]+)$').firstMatch(url);
        final fileName = match != null ? match.group(1)! : null;

        if (fileName != null && !fileNames.contains(fileName)) {
          await supabase.from('resources').delete().eq('id', res['id']);
          print('🧹 Removed stale DB entry for missing file: $fileName');
        }
      }
    } catch (e) {
      print('❌ Sync error: $e');
    } finally {
      if (mounted) setState(() => _isSyncing = false);
    }
  }

  /// ✅ Upload file to Supabase Storage
  Future<void> _uploadFile() async {
    if (_isUploading) return;
    setState(() => _isUploading = true);

    try {
      final result = await FilePicker.platform.pickFiles(
        allowMultiple: false,
        type: FileType.any,
        withData: true,
      );

      if (result == null) {
        _showSnackBar("No file selected", Colors.orange);
        return;
      }

      final file = result.files.single;
      Uint8List? fileBytes = file.bytes;

      if (fileBytes == null && file.path != null) {
        fileBytes = await File(file.path!).readAsBytes();
      }

      if (fileBytes == null) {
        _showSnackBar("File could not be read", Colors.red);
        return;
      }

      String cleanName = file.name.replaceAll(RegExp(r'[^A-Za-z0-9_.-]'), '_');
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = '${timestamp}_$cleanName';
      final storagePath = 'resources/${widget.subjectId}/$fileName';

      print("📤 Uploading to: $storagePath");

      await supabase.storage.from('files').uploadBinary(
        storagePath,
        fileBytes,
        fileOptions: const FileOptions(upsert: true),
      );

      final fileUrl = supabase.storage.from('files').getPublicUrl(storagePath);

      await supabase.from('resources').insert({
        'subject_id': widget.subjectId,
        'title': cleanName,
        'file_url': fileUrl,
        'uploaded_at': DateTime.now().toIso8601String(),
      });

      _showSnackBar("Upload successful!", Colors.green);
      await _syncWithStorage(); // 🔁 refresh after upload
    } catch (e) {
      print("❌ Upload error: $e");
      _showSnackBar("Upload failed: $e", Colors.red);
    } finally {
      if (mounted) setState(() => _isUploading = false);
    }
  }

  /// 🗑️ Delete resource
  Future<void> _deleteResource(SubjectResource resource) async {
    try {
      final url = resource.fileUrl;
      const bucketPrefix = '/storage/v1/object/public/files/';
      final idx = url.indexOf(bucketPrefix);

      if (idx == -1) throw Exception("Invalid file URL format.");

      final filePath = url.substring(idx + bucketPrefix.length);
      print("🗑️ Deleting: $filePath");

      await supabase.storage.from('files').remove([filePath]);
      await supabase.from('resources').delete().eq('id', resource.id);

      _showSnackBar("Resource deleted successfully", Colors.green);
      await _syncWithStorage(); // 🔁 refresh after deletion
    } catch (e) {
      print("❌ Delete error: $e");
      _showSnackBar("Delete failed: $e", Colors.red);
    }
  }

  /// 🔗 Show file URL (and copy option)
  void _openFile(SubjectResource resource) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.tile,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "File URL",
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 8),
              SelectableText(
                resource.fileUrl,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.button,
                  ),
                  icon: const Icon(Icons.copy, color: Colors.black),
                  label: const Text(
                    "Copy URL",
                    style: TextStyle(color: Colors.black),
                  ),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: resource.fileUrl));
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: const Text("URL copied to clipboard!"),
                        backgroundColor: AppColors.button,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSnackBar(String message, Color color) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: AppTheme.lightTheme,
      child: Scaffold(
        appBar: AppBar(
          title: Text(
            "${widget.subjectName} Resources",
            style: const TextStyle(color: AppColors.textPrimary),
          ),
          backgroundColor: AppColors.appBar,
          elevation: 0,
          actions: [
            IconButton(
              onPressed: _syncWithStorage,
              icon: _isSyncing
                  ? const Padding(
                padding: EdgeInsets.all(8.0),
                child: CircularProgressIndicator(
                  color: AppColors.button,
                ),
              )
                  : const Icon(Icons.sync, color: AppColors.button),
              tooltip: 'Sync with Supabase',
            )
          ],
        ),
        body: StreamBuilder<List<Map<String, dynamic>>>(
          stream: _getResourcesStream(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _errorWidget(snapshot.error.toString());
            }

            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.button),
                ),
              );
            }

            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return _emptyWidget();
            }

            final resources = snapshot.data!
                .map((map) => SubjectResource.fromMap(map))
                .toList();

            return RefreshIndicator(
              onRefresh: _syncWithStorage,
              child: ListView.builder(
                itemCount: resources.length,
                itemBuilder: (context, index) {
                  final res = resources[index];
                  return Card(
                    color: AppColors.tile,
                    margin:
                    const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                    child: ListTile(
                      leading: const Icon(Icons.insert_drive_file,
                          color: AppColors.textSecondary),
                      title: Text(
                        res.title,
                        style: const TextStyle(color: AppColors.textPrimary),
                      ),
                      subtitle: Text(
                        "Uploaded: ${_formatDate(res.uploadedAt)}",
                        style:
                        const TextStyle(color: AppColors.textSecondary),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => _deleteResource(res),
                      ),
                      onTap: () => _openFile(res),
                    ),
                  );
                },
              ),
            );
          },
        ),
        floatingActionButton: FloatingActionButton(
          backgroundColor: AppColors.button,
          child: _isUploading
              ? const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
          )
              : const Icon(Icons.upload_file, color: Colors.black),
          onPressed: _isUploading ? null : _uploadFile,
        ),
      ),
    );
  }

  Widget _emptyWidget() => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: const [
        Icon(Icons.folder_open, size: 64, color: AppColors.textSecondary),
        SizedBox(height: 16),
        Text(
          "No resources uploaded yet.",
          style: TextStyle(color: AppColors.textPrimary, fontSize: 16),
        ),
        Text(
          "Tap + to upload your first file",
          style: TextStyle(color: AppColors.textSecondary, fontSize: 14),
        ),
      ],
    ),
  );

  Widget _errorWidget(String error) => Center(
    child: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        const Icon(Icons.error, color: Colors.red, size: 48),
        const SizedBox(height: 12),
        const Text(
          "Error loading resources",
          style: TextStyle(color: AppColors.textPrimary),
        ),
        Text(error, style: const TextStyle(color: Colors.red)),
      ],
    ),
  );

  Stream<List<Map<String, dynamic>>> _getResourcesStream() {
    return supabase
        .from('resources')
        .stream(primaryKey: ['id'])
        .eq('subject_id', widget.subjectId)
        .order('uploaded_at', ascending: false);
  }

  String _formatDate(DateTime date) =>
      "${date.day}/${date.month}/${date.year} ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
}
