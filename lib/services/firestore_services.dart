import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_query/models/servey.dart';

class FirestoreServices {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  //Collection Names
  static const String _surveyCollection = 'surveys';
  static const String _responseCollection = 'responses';

  // Add more Firestore related services here
  static Future<String> createSurvey(Survey survey) async {
    try {
      final docRef = await _firestore
          .collection(_surveyCollection)
          .add(survey.toMap());
      return docRef.id;
    } catch (e) {
      throw Exception('Error creating survey: $e');
    }
  }

  static Future<void> updateSurvey(String id, Survey survey) async {
    try {
      await _firestore
          .collection(_surveyCollection)
          .doc(id)
          .update(survey.toMap());
    } catch (e) {
      throw Exception('Error fetching survey: $e');
    }
  }

  static Future<void> deleteSurvey(String id) async {
    try {
      await _firestore.collection(_surveyCollection).doc(id).delete();
    } catch (e) {
      throw Exception('Error deleting survey: $e');
    }
  }

  //Delete survey and all its responses
  static Future<void> deleteSurveyWithResponses(String surveyId) async {
    final batch = _firestore.batch();
    try {
      final surveyRef = _firestore.collection(_surveyCollection).doc(surveyId);
      batch.delete(surveyRef);

      final responsesSnapshot = await _firestore
          .collection(_responseCollection)
          .where('surveyId', isEqualTo: surveyId)
          .get();
      for (var doc in responsesSnapshot.docs) {
        batch.delete(doc.reference);
      }
      //Delete the survey
      batch.delete(_firestore.collection(_surveyCollection).doc(surveyId));
      await batch.commit();
    } catch (e) {
      throw Exception('Error deleting survey with responses: $e');
    }
  }

  // Error handling utility
  static String handleFirestoreError(dynamic error) {
    if (error is FirebaseException) {
      switch (error.code) {
        case 'permission-denied':
          return 'Permission Denied: You do not have access to this resource.';
        case 'unavailable':
          return 'Service Unavailable: Please try again later.';
        case 'not-found':
          return 'Not Found: The requested document does not exist.';
        default:
          return 'Firestore Error: ${error.message}';
      }
    }
    return 'Unknown Error: $error';
  }
}
