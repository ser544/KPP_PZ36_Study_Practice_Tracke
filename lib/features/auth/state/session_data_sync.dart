import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' show User;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../practices/state/diary_provider.dart';
import '../../practices/state/practices_provider.dart';
import '../../practices/state/skills_provider.dart';
import '../../practices/state/tasks_provider.dart';
import '../data/auth_repository.dart';

/// Keeps the data of the cloud in step with the signed-in user.
///
/// After sign-in it loads the user's practices and skills; after sign-out it
/// makes the providers forget everything, so the next user never sees the
/// data of the previous one. It does not draw anything itself.
class SessionDataSync extends StatefulWidget {
  const SessionDataSync({super.key, required this.child});

  final Widget child;

  @override
  State<SessionDataSync> createState() => _SessionDataSyncState();
}

class _SessionDataSyncState extends State<SessionDataSync> {
  StreamSubscription<User?>? _subscription;

  @override
  void initState() {
    super.initState();

    final practices = context.read<PracticesProvider>();
    final skills = context.read<SkillsProvider>();
    final tasks = context.read<TasksProvider>();
    final diary = context.read<DiaryProvider>();

    // The stream reports the current user first, then every sign-in/out.
    _subscription = authRepository.authStateChanges().listen((user) {
      if (user == null) {
        practices.clear();
        skills.clear();
        tasks.clear();
        diary.clear();
      } else {
        practices.load();
        skills.load();
      }
    });
  }

  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
