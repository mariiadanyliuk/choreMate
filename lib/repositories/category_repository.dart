// ignore_for_file: prefer_initializing_formals

import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';

import '../core/widgets/task_card.dart';
import '../models/task_firestore.dart';
import 'auth_repository.dart';
import 'household_repository.dart';
import 'preferences_repository.dart';

/// Repository for the household zones
/// (`households/{householdId}/categories/{categoryId}`).
///
/// Firestore is used when the user is signed in; every save is mirrored to
/// the local `categories_config` so the screen still works offline/in tests.
class CategoryRepository {
  CategoryRepository({
    AuthRepository? authRepository,
    HouseholdRepository? households,
    PreferencesRepository? preferences,
  }) : _authRepository = authRepository ?? AuthRepository(),
       _households = households,
       _preferences = preferences ?? PreferencesRepository();

  static const Duration _timeout = Duration(seconds: 8);

  final AuthRepository _authRepository;
  HouseholdRepository? _households;
  final PreferencesRepository _preferences;

  HouseholdRepository get _householdRepository => _households ??=
      FirestoreHouseholdRepository(authRepository: _authRepository);

  Future<CollectionReference<Map<String, dynamic>>?> _collection() async {
    try {
      if (Firebase.apps.isEmpty || _authRepository.currentUser == null) {
        return null;
      }
      final String? householdId = await _householdRepository
          .currentHouseholdId();
      if (householdId == null) return null;
      return FirebaseFirestore.instance
          .collection('households')
          .doc(householdId)
          .collection('categories');
    } catch (_) {
      return null;
    }
  }

  /// Categories stored in Firestore, in display order, or null when the
  /// household has none yet / Firestore is unavailable.
  Future<List<TaskCategory>?> fetchCategories() async {
    final CollectionReference<Map<String, dynamic>>? collection =
        await _collection();
    if (collection == null) return null;
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await collection
          .orderBy('order')
          .get()
          .timeout(_timeout);
      if (snapshot.docs.isEmpty) return null;
      return <TaskCategory>[
        for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
            in snapshot.docs)
          ?categoryFromMap(doc.data()),
      ];
    } catch (_) {
      return null;
    }
  }

  /// Local `categories_config` (used offline and for old saved data).
  Future<Map<String, dynamic>?> fetchLocalConfig() =>
      _preferences.getCategoriesConfig();

  /// Replaces the stored list: local config + one Firestore document per
  /// zone, removing zones that were deleted.
  Future<void> saveCategories(List<TaskCategory> categories) async {
    await _preferences.saveCategoriesConfig(<String, dynamic>{
      'categories': <Map<String, dynamic>>[
        for (final TaskCategory category in categories)
          <String, dynamic>{
            'emoji': category.emoji,
            'name': category.name,
            'description': category.description,
            'color': category.color.toARGB32(),
          },
      ],
    });

    final CollectionReference<Map<String, dynamic>>? collection =
        await _collection();
    if (collection == null) return;
    try {
      final QuerySnapshot<Map<String, dynamic>> existing = await collection
          .get()
          .timeout(_timeout);
      final WriteBatch batch = FirebaseFirestore.instance.batch();
      final Set<String> keep = <String>{};
      for (int i = 0; i < categories.length; i++) {
        final String id = _docId(categories[i].name);
        keep.add(id);
        batch.set(collection.doc(id), categories[i].toFirestore(i));
      }
      for (final QueryDocumentSnapshot<Map<String, dynamic>> doc
          in existing.docs) {
        if (!keep.contains(doc.id)) batch.delete(doc.reference);
      }
      await batch.commit().timeout(_timeout);
    } on TimeoutException {
      // Offline — the SDK syncs the queued batch later.
    }
  }

  /// Uploads [categories] only when the household has none in Firestore yet.
  Future<void> seedIfEmpty(List<TaskCategory> categories) async {
    final CollectionReference<Map<String, dynamic>>? collection =
        await _collection();
    if (collection == null) return;
    try {
      final QuerySnapshot<Map<String, dynamic>> snapshot = await collection
          .limit(1)
          .get()
          .timeout(_timeout);
      if (snapshot.docs.isEmpty) await saveCategories(categories);
    } catch (_) {
      // Not critical: the next save will create the documents.
    }
  }

  /// Stable, readable document id derived from the zone name.
  static String _docId(String name) {
    final String slug = name
        .trim()
        .toLowerCase()
        .replaceAll(RegExp(r'[\s/]+'), '-')
        .replaceAll(RegExp(r'[^\p{L}\p{N}-]', unicode: true), '');
    return slug.isEmpty ? 'category-${name.hashCode.abs()}' : slug;
  }
}
