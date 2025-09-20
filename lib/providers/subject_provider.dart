import 'package:flutter/material.dart';
import '../models/subject.dart';

class SubjectProvider extends ChangeNotifier {
  final List<Subject> _subjects = [];

  List<Subject> get subjects => List.unmodifiable(_subjects);

  void addLocalSubject(Subject s) {
    _subjects.insert(0, s);
    notifyListeners();
  }

  void setSubjects(List<Subject> items) {
    _subjects.clear();
    _subjects.addAll(items);
    notifyListeners();
  }
}
