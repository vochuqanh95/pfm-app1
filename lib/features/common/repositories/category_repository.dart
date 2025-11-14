import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import 'base_repository.dart';

class CategoryRepository extends BaseRepository {
  CategoryRepository({
    required super.firestore,
    required super.auth,
  });

  CollectionReference<Map<String, dynamic>> get _categories =>
      db.collection('categories');

  Future<String> create({
    required String name,
    required String type,
    String? parentId,
    String? groupId,
    bool isSystem = false,
  }) async {
    final doc = _categories.doc();
    final scope = groupId == null ? userScope() : Scope.forGroup(groupId);
    await doc.set({
      'category_id': doc.id,
      ...scope.toMap(),
      'name': name,
      'type': type,
      'parent_id': parentId,
      'is_system': isSystem,
    });
    return doc.id;
  }

  Future<void> update(String categoryId, Map<String, dynamic> updates) async {
    await _categories.doc(categoryId).update(updates);
  }

  Future<void> delete(String categoryId) async {
    await _categories.doc(categoryId).delete();
  }

  Stream<List<Category>> watchByScope({String? groupId, String? type}) {
    Query<Map<String, dynamic>> query = _categories.orderBy('name');
    if (groupId != null) {
      query = query.where('group_id', isEqualTo: groupId);
    } else {
      query = query.where('user_id', isEqualTo: currentUserId);
    }
    if (type != null) {
      query = query.where('type', isEqualTo: type);
    }
    return query.snapshots().map((snap) {
      return snap.docs.map((doc) => Category.fromMap(doc.data())).toList();
    });
  }

  Stream<Map<String, List<Category>>> watchTree({String? groupId}) {
    return watchByScope(groupId: groupId).map((categories) {
      final Map<String, List<Category>> tree = {};
      for (final category in categories) {
        final parent = category.parentId ?? '_root';
        tree.putIfAbsent(parent, () => <Category>[]).add(category);
      }
      return tree;
    });
  }
}
