import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // optional - used for Timestamp

import '../../core/app_colors.dart';
import '../../models/subject.dart';
import '../../providers/subject_provider.dart';

class AddSubjectScreen extends StatefulWidget {
  const AddSubjectScreen({super.key});

  @override
  State<AddSubjectScreen> createState() => _AddSubjectScreenState();
}

class _AddSubjectScreenState extends State<AddSubjectScreen> {
  final TextEditingController _titleCtrl = TextEditingController();
  bool _saving = false;

  @override
  void dispose() {
    _titleCtrl.dispose();
    super.dispose();
  }

  Future<void> _createSubject(BuildContext context) async {
    final title = _titleCtrl.text.trim();
    if (title.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Please enter a subject name')));
      return;
    }

    setState(() => _saving = true);

    try {
      // Create a Subject object (local)
      final id = DateTime.now().millisecondsSinceEpoch.toString();
      final subject = Subject(
        id: id,
        title: title,
        colorHex: '', // optional, can set later
        createdAt: Timestamp.now(),
      );

      // Add locally via provider (works without Firebase)
      final provider = Provider.of<SubjectProvider>(context, listen: false);
      // Use whichever add method your provider exposes.
      // If your provider has addLocalSubject, use that. If addSubject, replace accordingly.
      try {
        provider.addLocalSubject(subject);
      } catch (e) {
        // fallback if provider method has different name
        try {
          provider.addSubject(subject);
        } catch (_) {
          // last resort: setSubjects with previously existing + new
          final current = provider.subjects;
          provider.setSubjects([subject, ...current]);
        }
      }

      // OPTIONAL: If you have Firebase ready, call your FirebaseService here to persist subject.
      // Example:
      // await FirebaseService().createSubject(currentUid, {'title': title, 'createdAt': FieldValue.serverTimestamp()});

      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Subject created')));
      Navigator.pop(context);
    } catch (err) {
      debugPrint('Create subject failed: $err');
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Failed to create subject')));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Add Subject'),
        backgroundColor: AppColors.surface,
        elevation: 0,
      ),
      backgroundColor: AppColors.background,
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Subject name',
                hintText: 'e.g. Blockchain, Math, AI',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 12),
            // optional: color selector placeholder
            Row(
              children: [
                const Text('Color (optional)', style: TextStyle(color: Colors.white70)),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () {
                    // TODO: open color picker
                  },
                  child: Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      gradient: AppColors.mainGradient,
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                )
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _saving ? null : () => _createSubject(context),
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                child: _saving
                    ? const SizedBox(width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Create Subject', style: TextStyle(fontSize: 16)),
              ),
            )
          ],
        ),
      ),
    );
  }
}
