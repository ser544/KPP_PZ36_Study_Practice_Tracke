import 'package:cloud_firestore/cloud_firestore.dart';

import 'models/diary_entry.dart';
import 'models/practice.dart';
import 'models/practice_task.dart';
import 'models/skill.dart';

// Conversion between app models and Cloud Firestore documents.
//
// Dates are stored as a `Timestamp` at UTC midnight of the chosen day, so the
// stored day does not depend on the time zone of the device.

Timestamp dayToTimestamp(DateTime date) {
  return Timestamp.fromDate(DateTime.utc(date.year, date.month, date.day));
}

DateTime timestampToDay(Timestamp timestamp) {
  final utc = timestamp.toDate().toUtc();
  return DateTime(utc.year, utc.month, utc.day);
}

DateTime _day(Object? value) {
  return value is Timestamp ? timestampToDay(value) : DateTime(1970);
}

/// Used to keep documents in the order they were created.
int createdAtKey(DocumentSnapshot<Map<String, dynamic>> doc) {
  final value = doc.data()?['createdAt'];
  // A document that was just written has no server time yet: put it last.
  return value is Timestamp ? value.millisecondsSinceEpoch : 9007199254740991;
}

// ------------------------------------------------------------- practices

Map<String, dynamic> practiceToMap(Practice practice) {
  return {
    'title': practice.title,
    'organization': practice.organization,
    'startDate': dayToTimestamp(practice.startDate),
    'endDate': dayToTimestamp(practice.endDate),
  };
}

Practice practiceFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
  final data = doc.data() ?? const <String, dynamic>{};
  return Practice(
    id: doc.id,
    title: data['title'] as String? ?? '',
    organization: data['organization'] as String? ?? '',
    startDate: _day(data['startDate']),
    endDate: _day(data['endDate']),
  );
}

// ----------------------------------------------------------------- tasks

Map<String, dynamic> taskToMap(PracticeTask task) {
  return {
    'practiceId': task.practiceId,
    'title': task.title,
    'description': task.description,
    'status': task.status.name,
  };
}

PracticeTask taskFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
  final data = doc.data() ?? const <String, dynamic>{};
  return PracticeTask(
    id: doc.id,
    practiceId: data['practiceId'] as String? ?? '',
    title: data['title'] as String? ?? '',
    description: data['description'] as String? ?? '',
    status: TaskStatus.values.asNameMap()[data['status']] ?? TaskStatus.todo,
  );
}

// ----------------------------------------------------------------- diary

Map<String, dynamic> diaryToMap(DiaryEntry entry) {
  return {
    'practiceId': entry.practiceId,
    'date': dayToTimestamp(entry.date),
    'hours': entry.hours,
    'text': entry.text,
  };
}

DiaryEntry diaryFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
  final data = doc.data() ?? const <String, dynamic>{};
  return DiaryEntry(
    id: doc.id,
    practiceId: data['practiceId'] as String? ?? '',
    date: _day(data['date']),
    hours: (data['hours'] as num?)?.toDouble() ?? 0,
    text: data['text'] as String? ?? '',
  );
}

// ---------------------------------------------------------------- skills

Map<String, dynamic> skillToMap(Skill skill) {
  return {
    'practiceId': skill.practiceId,
    'title': skill.title,
    'description': skill.description,
  };
}

Skill skillFromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
  final data = doc.data() ?? const <String, dynamic>{};
  return Skill(
    id: doc.id,
    practiceId: data['practiceId'] as String?,
    title: data['title'] as String? ?? '',
    description: data['description'] as String? ?? '',
  );
}
