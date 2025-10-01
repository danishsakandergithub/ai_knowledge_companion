import 'dart:io';
import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:open_file/open_file.dart';
import '../../models/subject_resource_model.dart';

class ResourceManager extends StatefulWidget {
  final String subjectId;
  final String subjectName;

  const ResourceManager({Key? key, required this.subjectId, required this.subjectName}) : super(key: key);

  @override
  State<ResourceManager> createState() => _ResourceManagerState();
}

class _ResourceManagerState extends State<ResourceManager> {
  late Box<SubjectResource> resourceBox;

  @override
  void initState() {
    super.initState();
    resourceBox = Hive.box<SubjectResource>('resources');
  }

  Future<void> _addResource() async {
    // Pick a file
    final result = await FilePicker.platform.pickFiles();
    if (result == null) return;

    final file = File(result.files.single.path!);
    final fileName = result.files.single.name;

    // Save file locally
    final appDir = await getApplicationDocumentsDirectory();
    final savedFile = await file.copy('${appDir.path}/${DateTime.now().millisecondsSinceEpoch}_$fileName');

    // Create Hive object
    final resource = SubjectResource(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      subjectId: widget.subjectId,
      name: fileName,
      path: savedFile.path,
      createdAt: DateTime.now(),
    );

    // Save in Hive
    resourceBox.put(resource.id, resource);

    // Save metadata in Firestore
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('subjects')
        .doc(widget.subjectId)
        .collection('resources')
        .doc(resource.id)
        .set({
      'name': fileName,
      'localPath': savedFile.path,
      'createdAt': FieldValue.serverTimestamp(),
    });

    setState(() {});
  }

  Future<void> _deleteResource(SubjectResource resource) async {
    // Delete local file
    final file = File(resource.path);
    if (await file.exists()) await file.delete();

    // Delete from Hive
    resourceBox.delete(resource.id);

    // Delete from Firestore
    final uid = FirebaseAuth.instance.currentUser!.uid;
    await FirebaseFirestore.instance
        .collection('users')
        .doc(uid)
        .collection('subjects')
        .doc(widget.subjectId)
        .collection('resources')
        .doc(resource.id)
        .delete();

    setState(() {});
  }

  Future<void> _openResource(SubjectResource resource) async {
    final file = File(resource.path);
    if (await file.exists()) {
      await OpenFile.open(file.path);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('File not found!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final resources = resourceBox.values
        .where((res) => res.subjectId == widget.subjectId)
        .toList()
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.subjectName} Resources"),
      ),
      body: resources.isEmpty
          ? const Center(child: Text("No resources added yet. Tap + to add."))
          : ListView.builder(
        itemCount: resources.length,
        itemBuilder: (_, index) {
          final resource = resources[index];
          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              title: Text(resource.name),
              subtitle: Text(resource.createdAt.toLocal().toString()),
              leading: const Icon(Icons.insert_drive_file, color: Colors.blue),
              trailing: IconButton(
                icon: const Icon(Icons.delete, color: Colors.red),
                onPressed: () => _deleteResource(resource),
              ),
              onTap: () => _openResource(resource),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _addResource,
        child: const Icon(Icons.add),
      ),
    );
  }
}
