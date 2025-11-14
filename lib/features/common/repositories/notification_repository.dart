import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/models.dart';
import 'base_repository.dart';

class NotificationRepository extends BaseRepository {
  NotificationRepository({
    required super.firestore,
    required super.auth,
  });

  CollectionReference<Map<String, dynamic>> get _notifications =>
      db.collection('notifications');

  Stream<List<NotificationMessage>> watchMine() {
    return _notifications
        .where('user_id', isEqualTo: currentUserId)
        .orderBy('sent_at', descending: true)
        .snapshots()
        .map((snap) => snap.docs
            .map((doc) => NotificationMessage.fromMap(doc.data()))
            .toList());
  }

  Future<void> markRead(String notificationId, {bool read = true}) async {
    await _notifications.doc(notificationId).update({
      'read_status': read,
    });
  }
}
