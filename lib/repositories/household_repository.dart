// ignore_for_file: prefer_initializing_formals

import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../models/household.dart';
import 'auth_repository.dart';
import '../core/config/app_config.dart';

/// Failure with a ready-to-show message (unknown invite code, offline…).
class HouseholdException implements Exception {
  const HouseholdException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// Repository for `users/{uid}`, `households/{householdId}`, the `members`
/// subcollection and `invites/{code}`.
///
/// Every signed-in user belongs to one household. The first time a user opens
/// the app their own household is created (id = uid), with them as admin, so
/// tasks and categories always have a shared place to live.
abstract class HouseholdRepository {
  /// True when a signed-in user and Firestore are available.
  bool get isCloudAvailable;

  /// Id of the signed-in user's household, creating it on first use.
  /// Returns null when Firebase or the user is unavailable (tests, offline).
  Future<String?> currentHouseholdId();

  Future<Household?> getHousehold();

  /// Live list of household members.
  Stream<List<HouseholdMember>> watchMembers();

  /// Keeps the avatar in `users/{uid}` and the member card in sync.
  Future<void> updateUserPhoto(String? photoUrl);

  /// Household name when the user already finished onboarding (created or
  /// joined a household), otherwise null.
  Future<String?> onboardedHouseholdName();

  /// «Створити домогосподарство»: names the user's own household, publishes
  /// its invite code and marks onboarding as done.
  Future<Household> createHousehold(String name);

  /// «Приєднатися до наявного»: accepts a code or an invite link and adds the
  /// user to that household as a member. Returns the household.
  Future<Household> joinHousehold(String codeOrLink);

  /// Admin only: removes a member from the household (4.1.12).
  Future<void> removeMember(String memberId);

  /// Admin only: issues a new invite code; the old one stops working.
  Future<String> refreshInviteCode();

  /// Uid of the signed-in user (to tell «me» apart in the members list).
  String? get currentUserId;
}

class FirestoreHouseholdRepository implements HouseholdRepository {
  FirestoreHouseholdRepository({
    AuthRepository? authRepository,
    FirebaseFirestore? firestore,
  }) : _authRepository = authRepository ?? AuthRepository(),
       _firestore = firestore;

  static const Duration _timeout = Duration(seconds: 10);

  final AuthRepository _authRepository;
  FirebaseFirestore? _firestore;

  String? _cachedUid;
  String? _cachedHouseholdId;
  Future<String?>? _pending;

  @override
  bool get isCloudAvailable =>
      _authRepository.currentUser != null && _db != null;

  FirebaseFirestore? get _db {
    try {
      if (Firebase.apps.isEmpty) return null;
      return _firestore ??= FirebaseFirestore.instance;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String?> currentHouseholdId() {
    final User? user = _authRepository.currentUser;
    if (user == null) return Future<String?>.value();
    if (_cachedUid == user.uid && _cachedHouseholdId != null) {
      return Future<String?>.value(_cachedHouseholdId);
    }
    return _pending ??= _resolveHousehold(user).whenComplete(() {
      _pending = null;
    });
  }

  Future<String?> _resolveHousehold(User user) async {
    final FirebaseFirestore? db = _db;
    if (db == null) return null;
    try {
      final DocumentReference<Map<String, dynamic>> userRef = db
          .collection('users')
          .doc(user.uid);
      final DocumentSnapshot<Map<String, dynamic>> snapshot = await userRef
          .get()
          .timeout(_timeout);
      String? householdId = snapshot.data()?['householdId'] as String?;
      if (householdId != null &&
          householdId.isNotEmpty &&
          householdId != user.uid &&
          !await _isMemberOf(db, householdId, user.uid)) {
        // The admin removed this user: return to their own household and
        // show onboarding again.
        householdId = user.uid;
        await userRef
            .set(<String, dynamic>{
              'householdId': householdId,
              'role': MemberRole.admin.name,
              'onboarded': false,
            }, SetOptions(merge: true))
            .timeout(_timeout);
        final DocumentSnapshot<Map<String, dynamic>> own = await db
            .collection('households')
            .doc(householdId)
            .get()
            .timeout(_timeout);
        if (!own.exists) await _createHousehold(db, user, householdId);
      }
      if (householdId == null || householdId.isEmpty) {
        householdId = user.uid;
        await _createHousehold(db, user, householdId);
      }
      _cachedUid = user.uid;
      _cachedHouseholdId = householdId;
      appLog('Household: $householdId');
      return householdId;
    } catch (error) {
      appLog('Household lookup failed: $error');
      return null;
    }
  }

  /// One atomic batch: household + admin member + sample members + user doc.
  Future<void> _createHousehold(
    FirebaseFirestore db,
    User user,
    String householdId,
  ) async {
    final String name = (user.displayName ?? '').trim().isEmpty
        ? 'Марія Данилюк'
        : user.displayName!.trim();
    final DocumentReference<Map<String, dynamic>> householdRef = db
        .collection('households')
        .doc(householdId);
    final CollectionReference<Map<String, dynamic>> members = householdRef
        .collection('members');

    final WriteBatch batch = db.batch();
    batch.set(
      householdRef,
      Household(
        id: householdId,
        name: 'Сім’я ${name.split(' ').last}',
        ownerId: user.uid,
        inviteCode: householdId.substring(0, 6).toUpperCase(),
      ).toFirestore(),
    );
    batch.set(
      members.doc(user.uid),
      HouseholdMember(
        id: user.uid,
        displayName: name,
        email: user.email ?? '',
        initials: initialsFor(name),
        role: MemberRole.admin,
        photoUrl: user.photoURL,
      ).toFirestore(),
    );
    // The sample family from the Figma design, so assignees «ПД» and «ОД»
    // used by the demo chores exist in the database as well.
    for (final HouseholdMember sample in _sampleMembers) {
      batch.set(members.doc(sample.id), sample.toFirestore());
    }
    batch.set(db.collection('users').doc(user.uid), <String, dynamic>{
      'displayName': name,
      'email': user.email ?? '',
      'photoUrl': user.photoURL,
      'householdId': householdId,
      'role': MemberRole.admin.name,
      'createdAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await batch.commit().timeout(_timeout);
  }

  static const List<HouseholdMember> _sampleMembers = <HouseholdMember>[
    HouseholdMember(
      id: 'sample-petro',
      displayName: 'Петро Данилюк',
      email: 'petro@home.ua',
      initials: 'ПД',
    ),
    HouseholdMember(
      id: 'sample-olena',
      displayName: 'Олена Данилюк',
      email: 'olesia@home.ua',
      initials: 'ОД',
    ),
  ];

  @override
  Future<Household?> getHousehold() async {
    final String? householdId = await currentHouseholdId();
    final FirebaseFirestore? db = _db;
    if (householdId == null || db == null) return null;
    try {
      final DocumentSnapshot<Map<String, dynamic>> snapshot = await db
          .collection('households')
          .doc(householdId)
          .get()
          .timeout(_timeout);
      final Map<String, dynamic>? data = snapshot.data();
      return data == null ? null : Household.fromFirestore(snapshot.id, data);
    } catch (_) {
      return null;
    }
  }

  @override
  Stream<List<HouseholdMember>> watchMembers() async* {
    final String? householdId = await currentHouseholdId();
    final FirebaseFirestore? db = _db;
    if (householdId == null || db == null) return;
    yield* db
        .collection('households')
        .doc(householdId)
        .collection('members')
        .snapshots()
        .map((QuerySnapshot<Map<String, dynamic>> snapshot) {
          final List<HouseholdMember> members = snapshot.docs
              .map(
                (QueryDocumentSnapshot<Map<String, dynamic>> doc) =>
                    HouseholdMember.fromFirestore(doc.id, doc.data()),
              )
              .toList();
          // Admin first, then by name.
          members.sort((HouseholdMember a, HouseholdMember b) {
            if (a.isAdmin != b.isAdmin) return a.isAdmin ? -1 : 1;
            return a.displayName.compareTo(b.displayName);
          });
          return members;
        });
  }

  Future<bool> _isMemberOf(
    FirebaseFirestore db,
    String householdId,
    String uid,
  ) async {
    try {
      final DocumentSnapshot<Map<String, dynamic>> member = await db
          .collection('households')
          .doc(householdId)
          .collection('members')
          .doc(uid)
          .get()
          .timeout(_timeout);
      return member.exists;
    } on FirebaseException catch (e) {
      // Security rules deny reading a household you no longer belong to.
      if (e.code == 'permission-denied') return false;
      rethrow;
    }
  }

  @override
  String? get currentUserId => _authRepository.currentUser?.uid;

  @override
  Future<void> removeMember(String memberId) async {
    final User user = _requireUser();
    final FirebaseFirestore db = _requireDb();
    if (memberId == user.uid) {
      throw const HouseholdException('Не можна вилучити себе.');
    }
    final String? householdId = await currentHouseholdId();
    if (householdId == null) {
      throw const HouseholdException('Домогосподарство не знайдено.');
    }
    try {
      await db
          .collection('households')
          .doc(householdId)
          .collection('members')
          .doc(memberId)
          .delete()
          .timeout(_timeout);
    } on FirebaseException catch (e) {
      throw HouseholdException(
        e.code == 'permission-denied'
            ? 'Вилучати учасників може лише адміністратор.'
            : 'Не вдалося вилучити учасника.',
      );
    } catch (_) {
      throw const HouseholdException('Не вдалося вилучити учасника.');
    }
  }

  /// 6 characters without look-alikes (0/O, 1/I/L).
  static String _generateCode() {
    const String alphabet = 'ABCDEFGHJKMNPQRSTUVWXYZ23456789';
    final Random random = Random.secure();
    return List<String>.generate(
      6,
      (_) => alphabet[random.nextInt(alphabet.length)],
    ).join();
  }

  @override
  Future<String> refreshInviteCode() async {
    final User user = _requireUser();
    final FirebaseFirestore db = _requireDb();
    final String? householdId = await currentHouseholdId();
    if (householdId == null) {
      throw const HouseholdException('Домогосподарство не знайдено.');
    }
    final DocumentReference<Map<String, dynamic>> householdRef = db
        .collection('households')
        .doc(householdId);
    try {
      final DocumentSnapshot<Map<String, dynamic>> household =
          await householdRef.get().timeout(_timeout);
      final String? oldCode = household.data()?['inviteCode'] as String?;
      final String newCode = _generateCode();

      final WriteBatch batch = db.batch();
      batch.set(db.collection('invites').doc(newCode), <String, dynamic>{
        'householdId': householdId,
        'createdBy': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
      if (oldCode != null && oldCode.isNotEmpty && oldCode != newCode) {
        batch.delete(db.collection('invites').doc(oldCode));
      }
      batch.update(householdRef, <String, dynamic>{'inviteCode': newCode});
      await batch.commit().timeout(_timeout);
      return newCode;
    } on FirebaseException catch (e) {
      throw HouseholdException(
        e.code == 'permission-denied'
            ? 'Оновлювати код може лише власник домогосподарства.'
            : 'Не вдалося оновити код.',
      );
    } on HouseholdException {
      rethrow;
    } catch (_) {
      throw const HouseholdException('Не вдалося оновити код.');
    }
  }

  User _requireUser() {
    final User? user = _authRepository.currentUser;
    if (user == null) {
      throw const HouseholdException('Увійдіть в акаунт.');
    }
    return user;
  }

  FirebaseFirestore _requireDb() {
    final FirebaseFirestore? db = _db;
    if (db == null) {
      throw const HouseholdException('Хмарна база недоступна.');
    }
    return db;
  }

  @override
  Future<String?> onboardedHouseholdName() async {
    final User? user = _authRepository.currentUser;
    final FirebaseFirestore? db = _db;
    if (user == null || db == null) return null;
    try {
      final DocumentSnapshot<Map<String, dynamic>> userDoc = await db
          .collection('users')
          .doc(user.uid)
          .get()
          .timeout(_timeout);
      final Map<String, dynamic>? data = userDoc.data();
      if (data == null || data['onboarded'] != true) return null;
      final Household? household = await getHousehold();
      return household?.name;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Household> createHousehold(String name) async {
    final User user = _requireUser();
    final FirebaseFirestore db = _requireDb();
    final String trimmed = name.trim();
    if (trimmed.isEmpty) {
      throw const HouseholdException('Вкажіть назву домогосподарства.');
    }

    // The user's own household always has id = uid. Make sure it exists
    // (it is created on first launch) and switch back to it.
    final String householdId = user.uid;
    final DocumentReference<Map<String, dynamic>> householdRef = db
        .collection('households')
        .doc(householdId);
    try {
      final DocumentSnapshot<Map<String, dynamic>> existing = await householdRef
          .get()
          .timeout(_timeout);
      if (!existing.exists) {
        await _createHousehold(db, user, householdId);
      }
      final String inviteCode =
          (existing.data()?['inviteCode'] as String?) ??
          householdId.substring(0, 6).toUpperCase();

      final WriteBatch batch = db.batch();
      batch.set(householdRef, <String, dynamic>{
        'name': trimmed,
        'inviteCode': inviteCode,
      }, SetOptions(merge: true));
      batch.set(db.collection('invites').doc(inviteCode), <String, dynamic>{
        'householdId': householdId,
        'createdBy': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
      batch.set(db.collection('users').doc(user.uid), <String, dynamic>{
        'householdId': householdId,
        'role': MemberRole.admin.name,
        'onboarded': true,
      }, SetOptions(merge: true));
      await batch.commit().timeout(_timeout);

      _cachedUid = user.uid;
      _cachedHouseholdId = householdId;
      return Household(
        id: householdId,
        name: trimmed,
        ownerId: user.uid,
        inviteCode: inviteCode,
      );
    } on HouseholdException {
      rethrow;
    } catch (_) {
      throw const HouseholdException(
        'Не вдалося створити домогосподарство. Спробуйте ще раз.',
      );
    }
  }

  /// «CODE: XK9-DAN», «https://choreMate.app/join/XK9DAN» → «XK9DAN».
  static String normalizeInviteCode(String input) {
    String code = input.trim();
    final int cut = code.lastIndexOf(RegExp(r'[/:]'));
    if (cut >= 0) code = code.substring(cut + 1);
    return code.replaceAll(RegExp(r'[^A-Za-z0-9]'), '').toUpperCase();
  }

  @override
  Future<Household> joinHousehold(String codeOrLink) async {
    final User user = _requireUser();
    final FirebaseFirestore db = _requireDb();
    final String code = normalizeInviteCode(codeOrLink);
    if (code.isEmpty) {
      throw const HouseholdException('Вкажіть код запрошення.');
    }

    try {
      final DocumentSnapshot<Map<String, dynamic>> invite = await db
          .collection('invites')
          .doc(code)
          .get()
          .timeout(_timeout);
      final String? householdId = invite.data()?['householdId'] as String?;
      if (householdId == null || householdId.isEmpty) {
        throw const HouseholdException('Запрошення з таким кодом не знайдено.');
      }

      final String name = (user.displayName ?? '').trim().isEmpty
          ? (user.email ?? 'Учасник')
          : user.displayName!.trim();
      final WriteBatch batch = db.batch();
      batch.set(
        db
            .collection('households')
            .doc(householdId)
            .collection('members')
            .doc(user.uid),
        <String, dynamic>{
          ...HouseholdMember(
            id: user.uid,
            displayName: name,
            email: user.email ?? '',
            initials: initialsFor(name),
            photoUrl: user.photoURL,
          ).toFirestore(),
          // Lets the security rules check the invite this member used.
          'inviteCode': code,
        },
      );
      batch.set(db.collection('users').doc(user.uid), <String, dynamic>{
        'householdId': householdId,
        'role': MemberRole.member.name,
        'onboarded': true,
      }, SetOptions(merge: true));
      await batch.commit().timeout(_timeout);

      _cachedUid = user.uid;
      _cachedHouseholdId = householdId;
      final Household? household = await getHousehold();
      return household ??
          Household(
            id: householdId,
            name: 'Домогосподарство',
            ownerId: '',
            inviteCode: code,
          );
    } on HouseholdException {
      rethrow;
    } catch (_) {
      throw const HouseholdException(
        'Не вдалося приєднатися. Перевірте код і спробуйте ще раз.',
      );
    }
  }

  @override
  Future<void> updateUserPhoto(String? photoUrl) async {
    final User? user = _authRepository.currentUser;
    final String? householdId = await currentHouseholdId();
    final FirebaseFirestore? db = _db;
    if (user == null || householdId == null || db == null) return;
    final WriteBatch batch = db.batch();
    batch.set(db.collection('users').doc(user.uid), <String, dynamic>{
      'photoUrl': photoUrl,
    }, SetOptions(merge: true));
    batch.set(
      db
          .collection('households')
          .doc(householdId)
          .collection('members')
          .doc(user.uid),
      <String, dynamic>{'photoUrl': photoUrl},
      SetOptions(merge: true),
    );
    await batch.commit().timeout(_timeout);
  }
}
