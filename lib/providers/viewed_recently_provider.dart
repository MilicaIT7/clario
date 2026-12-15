import 'package:flutter/material.dart';
import 'package:clario/models/viewed_teacher_model.dart';

class ViewedRecentlyProvider with ChangeNotifier {
  final Map<String, ViewedTeacherModel> _viewedItems = {};

  // Poslednje pregledani prvi
  List<ViewedTeacherModel> get getViewedItems {
    final list = _viewedItems.values.toList();
    list.sort((a, b) => b.viewedAt.compareTo(a.viewedAt));
    return list;
  }

  void addViewedTeacher({required String teacherId}) {
    _viewedItems[teacherId] = ViewedTeacherModel(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      teacherId: teacherId,
      viewedAt: DateTime.now(),
    );
    notifyListeners();
  }

  void clearViewed() {
    _viewedItems.clear();
    notifyListeners();
  }
}