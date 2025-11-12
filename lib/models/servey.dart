import 'package:cloud_firestore/cloud_firestore.dart';

class Survey {
  final String? id;
  final String title;
  final String description;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<Question> questions;
  final String createdBy;
  final bool isActive;



  Survey({
    this.id,
    required this.title,
    required this.description,
    required this.createdAt,
    required this.updatedAt,
    required this.questions,
    required this.createdBy,
    this.isActive = true,
  });

  factory Survey.fromFirestore(DocumentSnapshot doc) {
    Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

    return Survey(
      id: doc.id,
      title: data['title'] ?? '',
      description: data['description'] ?? '',
      questions: (data['questions'] as List<dynamic>?)?.map((q) => Question.fromMap(q)).toList() ?? [],
      createdAt: (data['createdAt'] as Timestamp).toDate() ?? DateTime.now(),
      updatedAt: (data['updatedAt'] as Timestamp).toDate() ?? DateTime.now(),
      createdBy: data['createdBy'] ?? '',
      isActive: data['isActive'] ?? true,
      
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'description': description,
      'questions': questions.map((q) => q.toMap()).toList(),
      'createdAt': Timestamp.fromDate(createdAt),
      'updatedAt': Timestamp.fromDate(updatedAt),
      'createdBy': createdBy,
      'isActive': isActive,
    };
  }

  // Method to create a copy of the survey with updated fields
  Survey copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<Question>? questions,
    String? createdBy,
    bool? isActive,
  }) {
    return Survey(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      questions: questions ?? this.questions,
      createdBy: createdBy ?? this.createdBy,
      isActive: isActive ?? this.isActive,
    );
  }
}

  

class Question {
  final String id;
  final String text;
  final QuestionType type;
  final List<String> options;
  final bool isRequired;

  Question({
    required this.id,
    required this.text,
    required this.type,
    this.options = const [],
    this.isRequired = true,
  });

  factory Question.fromMap(Map<String, dynamic> data) {
    return Question(
      id: data['id'] ?? '',
      text: data['text'] ?? '',
      type: QuestionType.values.firstWhere((e) => e.toString() == 'QuestionType.${data['type']}', orElse: () => QuestionType.text),
      options: List<String>.from(data['options'] ?? []),
      isRequired: data['isRequired'] ?? true,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'text': text,
      'type': type.toString().split('.').last,
      'options': options,
      'isRequired': isRequired,
    };
  }
}

enum QuestionType {
  singleChoice,
  multipleChoice,
  text,
  rating,
  yesNo,
}

class SurveyResponse {
  final String id;
  final String surveyId;
  final String respondentEmail;
  final String respondentName;
  final DateTime submittedAt;
  final List<Answer> answers;

  SurveyResponse({
    required this.id,
    required this.surveyId,
    required this.respondentEmail,
    required this.respondentName,
    required this.submittedAt,
    required this.answers,
  });
}

class Answer {
  final String questionId;
  final dynamic response;
  final List<String> selectedOptions;
  final int rating;

  Answer({
    required this.questionId,
    this.response,
    this.selectedOptions = const [],
    this.rating = 0,
  });
}