import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../core/widgets/async_value_widget.dart';
import '../../common/models/models.dart';
import '../../common/providers/repository_providers.dart';

class NotificationsPage extends ConsumerWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(notificationStreamProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Notifications')),
      body: AsyncValueWidget<List<NotificationMessage>>(
        value: notificationsAsync,
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('You are all caught up!'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemBuilder: (context, index) {
              final notification = items[index];
              return Card(
                child: ListTile(
                  leading: Icon(
                    notification.readStatus ? Icons.mark_email_read : Icons.markunread,
                  ),
                  title: Text(notification.type),
                  subtitle: Text('${notification.message}\n${DateFormat.yMMMd().add_Hm().format(notification.sentAt)}'),
                  isThreeLine: true,
                  trailing: notification.readStatus
                      ? null
                      : TextButton(
                          onPressed: () => ref
                              .read(notificationRepositoryProvider)
                              .markRead(notification.notificationId),
                          child: const Text('Mark read'),
                        ),
                ),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemCount: items.length,
          );
        },
      ),
    );
  }
}
