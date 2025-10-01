import 'dart:io';
import 'package:ai_knowledge_companion/ui/screens/subject_hub_page.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../core/app_color.dart';
import '../../models/profile_manager.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final profileManager = ProfileManager();

  @override
  void initState() {
    super.initState();
    ProfileManager.init().then((_) {
      setState(() {});
    });
  }

  Future<void> _addSubjectDialog(BuildContext context) async {
    final controller = TextEditingController();
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Add Subject"),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(hintText: "Enter subject name"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              final subjectName = controller.text.trim();
              if (subjectName.isNotEmpty) {
                final uid = FirebaseAuth.instance.currentUser!.uid;
                await FirebaseFirestore.instance
                    .collection("users")
                    .doc(uid)
                    .collection("subjects")
                    .add({
                  "name": subjectName,
                  "createdAt": FieldValue.serverTimestamp(),
                });
              }
              Navigator.pop(context);
            },
            child: const Text("Add"),
          ),
        ],
      ),
    );
  }

  Future<void> _editSubjectDialog(BuildContext context, String docId, String currentName) async {
    final controller = TextEditingController(text: currentName);
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Rename Subject"),
        content: TextField(controller: controller),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
          ElevatedButton(
            onPressed: () async {
              final newName = controller.text.trim();
              if (newName.isNotEmpty) {
                final uid = FirebaseAuth.instance.currentUser!.uid;
                await FirebaseFirestore.instance
                    .collection("users")
                    .doc(uid)
                    .collection("subjects")
                    .doc(docId)
                    .update({"name": newName});
              }
              Navigator.pop(context);
            },
            child: const Text("Save"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final profileName = profileManager.userName ?? user?.email ?? "User";

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              backgroundImage: profileManager.profileImagePath != null
                  ? FileImage(File(profileManager.profileImagePath!))
                  : null,
              child: profileManager.profileImagePath == null ? const Icon(Icons.person) : null,
            ),
            const SizedBox(width: 12),
            Text(profileName),
          ],
        ),
      ),
      drawer: Drawer(
        child: ListView(
          children: [
            DrawerHeader(
              decoration: const BoxDecoration(color: AppColors.button),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundImage: profileManager.profileImagePath != null
                        ? FileImage(File(profileManager.profileImagePath!))
                        : null,
                    child: profileManager.profileImagePath == null
                        ? const Icon(Icons.person, size: 40)
                        : null,
                  ),
                  const SizedBox(height: 10),
                  Text(profileName, style: const TextStyle(color: Colors.white, fontSize: 18)),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.edit),
              title: const Text("Edit Name"),
              onTap: () async {
                final controller = TextEditingController(text: profileManager.userName ?? "");
                await showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text("Edit Name"),
                    content: TextField(controller: controller),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancel")),
                      ElevatedButton(
                        onPressed: () async {
                          final newName = controller.text.trim();
                          if (newName.isNotEmpty) {
                            await profileManager.setUserName(newName);
                            setState(() {});
                          }
                          Navigator.pop(context);
                        },
                        child: const Text("Save"),
                      )
                    ],
                  ),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.image),
              title: const Text("Change Profile Picture"),
              onTap: () async {
                await profileManager.pickAndSetProfileImage();
                setState(() {});
                Navigator.pop(context);
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout),
              title: const Text("Logout"),
              onTap: () async => await FirebaseAuth.instance.signOut(),
            ),
          ],
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: StreamBuilder<QuerySnapshot>(
          stream: FirebaseFirestore.instance
              .collection("users")
              .doc(user!.uid)
              .collection("subjects")
              .orderBy("createdAt", descending: true)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
              return const Center(
                  child: Text("No subjects yet. Tap + to add one!", style: TextStyle(color: AppColors.textPrimary)));
            }

            final subjects = snapshot.data!.docs;

            return ListView.builder(
              itemCount: subjects.length,
              itemBuilder: (context, index) {
                final doc = subjects[index];
                final data = doc.data() as Map<String, dynamic>? ?? {};
                final subjectName = data["name"] ?? "Unnamed";

                return Card(
                  color: AppColors.tile,
                  margin: const EdgeInsets.symmetric(vertical: 8),
                  child: ListTile(
                    title: Text(subjectName, style: const TextStyle(color: AppColors.textPrimary)),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) async {
                        final uid = FirebaseAuth.instance.currentUser!.uid;
                        if (value == "edit") {
                          _editSubjectDialog(context, doc.id, subjectName);
                        } else if (value == "delete") {
                          await FirebaseFirestore.instance
                              .collection("users")
                              .doc(uid)
                              .collection("subjects")
                              .doc(doc.id)
                              .delete();
                        }
                      },
                      itemBuilder: (context) => const [
                        PopupMenuItem(value: "edit", child: Text("Rename")),
                        PopupMenuItem(value: "delete", child: Text("Delete")),
                      ],
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => SubjectHubPage(
                            subjectId: doc.id,       // ✅ Pass ID
                            subjectName: subjectName, // ✅ Pass Name
                          ),
                        ),
                      );
                    },
                  ),
                );
              },
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: AppColors.button,
        child: const Icon(Icons.add, color: Colors.white),
        onPressed: () => _addSubjectDialog(context),
      ),
    );
  }
}
