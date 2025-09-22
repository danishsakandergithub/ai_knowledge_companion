import 'package:ai_knowledge_companion/ui/screens/subject_resource_model.dart';
import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../core/app_color.dart';
import 'package:file_picker/file_picker.dart';

class SubjectDetailsScreen extends StatefulWidget {
  final String subjectId;
  final String subjectName;

  const SubjectDetailsScreen({
    super.key,
    required this.subjectId,
    required this.subjectName,
  });

  @override
  State<SubjectDetailsScreen> createState() => _SubjectDetailsScreenState();
}

class _SubjectDetailsScreenState extends State<SubjectDetailsScreen> {
  late Box<SubjectResource> resourceBox;

  @override
  void initState() {
    super.initState();
    openHiveBox();
  }

  Future<void> openHiveBox() async {
    resourceBox = await Hive.openBox<SubjectResource>('resources_${widget.subjectId}');
    setState(() {});
  }

  Future<void> _addResource() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(type: FileType.any);

    if (result != null && result.files.single.path != null) {
      String path = result.files.single.path!;
      String name = result.files.single.name;

      final resource = SubjectResource(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: name,
        path: path,
        createdAt: DateTime.now(),
      );

      await resourceBox.put(resource.id, resource);
      setState(() {});
    }
  }

  Future<void> _deleteResource(String id) async {
    await resourceBox.delete(id);
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    if (!Hive.isBoxOpen('resources_${widget.subjectId}')) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final resources = resourceBox.values.toList().cast<SubjectResource>()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      appBar: AppBar(title: Text(widget.subjectName)),
      body: resources.isEmpty
          ? const Center(
        child: Text(
          "No resources yet. Tap + to add.",
          style: TextStyle(color: AppColors.textPrimary),
        ),
      )
          : ListView.builder(
        itemCount: resources.length,
        itemBuilder: (context, index) {
          final res = resources[index];
          return Card(
            color: AppColors.tile,
            margin: const EdgeInsets.symmetric(vertical: 8),
            child: ListTile(
              title: Text(res.name),
              subtitle: Text(res.path),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _deleteResource(res.id),
              ),
              onTap: () {},
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.button,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: _addResource,
      ),
    );
  }
}
