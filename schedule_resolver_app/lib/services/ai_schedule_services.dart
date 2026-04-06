
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import '../models/task_model.dart';
import '../models/schedule_analysis.dart';

class AiScheduleService extends ChangeNotifier {

  ScheduleAnalysis? _currentAnalysis;
  bool _isLoading = false;
  String? _errorMessage;

  final String _apiKey = '';

  ScheduleAnalysis? get currentAnalysis => _currentAnalysis;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> analyzeSchedule(List<TaskModel> task) async {
    if (_apiKey.isEmpty || task.isEmpty) return;
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final model = GenerativeModel(model: 'gemimi-2.5-flash', apiKey: _apiKey);
      final taskJson = jsonEncode(task.map((t) => t.toJson()).toList());
      final prompt = """
      
      You are an Expert Student Scheduling assistant. The user has provided the following task for their day in JSON format:
      $taskJson
      
      Your job is to analyze these tasks, and Identify any overlaps or conflicts in their start and end times, and suggest a better balanced schedule.
      Consider their urgency, importance, and required energy level.
      
      Please provide exactly 4 sections of markdown text:
      
      1. ### DETECTED CONFLICTS
      Lis any scheduling conflicts or state that their are none.
      2. ### RANKED TASK
      Rank which task need attention first based on urgency, importance and energy, provide a brief reason for each.
      3. ### RECOMMENDED SCHEDULE
      Provide a revised daily timeline view adjusting the task times to resolve conflicts and balance the student's workload, study time, and rest.
      4. ### EXPLANATION
      Explain why this recommendation was made in simple language that a student would easily understand.
      
      Ensure the markdown is well-formatted and easy to read. Do not include extra text outside of these headers
      
      """;

      final content = [Content.text(prompt)];
      final response = await model.generateContent(content);

      _currentAnalysis = _parseResponse(response.text?? '');

    } catch (e) {
      _errorMessage = 'Failed: \$e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  ScheduleAnalysis _parseResponse (String fullText) {
    String conflicts = "",
        rankedTask = "",
        recommendedSchedule = "",
        explanation = "";

    final sections = fullText.split('###');
    for (var section in sections) {
      if (section.startsWith('DETECTED CONFLICTS')) conflicts = section.replaceFirst('DETECTED CONFLICTS', '').trim();
      else if (section.startsWith('RANKED TASK')) rankedTask = section.replaceFirst('RANKED TASK', '').trim();
      else if (section.startsWith('RECOMMENDED SCHEDULE')) recommendedSchedule = section.replaceFirst('RECOMMENDED SCHEDULE', '').trim();
      else if (section.startsWith('EXPLANATION')) explanation = section.replaceFirst('EXPLANATION', '').trim();
    }

    return ScheduleAnalysis(
        conflicts: conflicts,
        rankedTask: rankedTask,
        recommendedSchedule: recommendedSchedule,
        explanation: explanation
    );


  }

}
