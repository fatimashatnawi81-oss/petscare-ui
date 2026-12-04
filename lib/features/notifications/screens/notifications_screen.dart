import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/notification_provider.dart';
import '../../../core/theme/app_theme.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<NotificationProvider>(context, listen: false)
          .fetchNotifications();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('الإشعارات',
            style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        actions: [
          Consumer<NotificationProvider>(
            builder: (context, provider, child) {
              if (provider.unreadCount == 0) return const SizedBox();
              return TextButton.icon(
                onPressed: () => provider.markAllAsRead(),
                icon: const Icon(Icons.done_all, color: AppTheme.primaryColor),
                label: const Text('تحديد الكل كمقروء',
                    style: TextStyle(color: AppTheme.primaryColor)),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
          child: Consumer<NotificationProvider>(
            builder: (context, provider, child) {
              if (provider.isLoading) {
                return const Center(
                    child: CircularProgressIndicator(
                        color: AppTheme.primaryColor));
              }
              if (provider.errorMessage != null) {
                return Center(
                    child: Text(provider.errorMessage!,
                        style: const TextStyle(color: Colors.red)));
              }
              if (provider.notifications.isEmpty) {
                return const Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.notifications_off_outlined,
                          size: 80, color: Colors.grey),
                      SizedBox(height: 16),
                      Text('لا توجد إشعارات حالياً.',
                          style: TextStyle(fontSize: 18, color: Colors.grey)),
                    ],
                  ),
                );
              }

              return ListView.builder(
                padding: const EdgeInsets.all(24),
                itemCount: provider.notifications.length,
                itemBuilder: (context, index) {
                  final notif = provider.notifications[index];
                  return Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color:
                          notif.isUnread ? Colors.white : Colors.grey.shade50,
                      borderRadius: BorderRadius.circular(16),
                      border: notif.isUnread
                          ? Border.all(
                              color: AppTheme.primaryColor.withOpacity(0.3),
                              width: 1.5)
                          : null,
                      boxShadow: notif.isUnread
                          ? [
                              BoxShadow(
                                  color:
                                      AppTheme.primaryColor.withOpacity(0.05),
                                  blurRadius: 10)
                            ]
                          : [],
                    ),
                    child: ListTile(
                      onTap: () => provider.markAsRead(notif.id),
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 16, vertical: 8),
                      leading: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: notif.isUnread
                              ? AppTheme.primaryColor.withOpacity(0.1)
                              : Colors.grey.shade200,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.notifications,
                          color: notif.isUnread
                              ? AppTheme.primaryColor
                              : Colors.grey,
                        ),
                      ),
                      title: Text(
                        notif.title,
                        style: TextStyle(
                          fontWeight: notif.isUnread
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: notif.isUnread
                              ? AppTheme.textDark
                              : Colors.grey[700],
                        ),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(height: 4),
                          Text(notif.message,
                              style: TextStyle(
                                  color: Colors.grey[600], fontSize: 13)),
                          const SizedBox(height: 8),
                          Text(
                            DateFormat('yyyy-MM-dd | hh:mm a')
                                .format(notif.createdAt.toLocal()),
                            style: TextStyle(
                                fontSize: 11, color: Colors.grey[400]),
                          ),
                        ],
                      ),
                      trailing: notif.isUnread
                          ? Container(
                              width: 10,
                              height: 10,
                              decoration: const BoxDecoration(
                                  color: Colors.red, shape: BoxShape.circle))
                          : null,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}
