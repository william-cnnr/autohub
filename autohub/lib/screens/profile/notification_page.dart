import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../services/notification_service.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({
    super.key,
  });

  @override
  State<NotificationPage> createState() =>
      _NotificationPageState();
}

class _NotificationPageState
    extends State<NotificationPage> {
  final NotificationService _notificationService =
      NotificationService.instance;

  // ============================================================
  // FORMAT WAKTU
  // ============================================================

  String _formatTime(Timestamp? timestamp) {
    if (timestamp == null) {
      return 'Baru saja';
    }

    final DateTime date =
        timestamp.toDate();

    final DateTime now =
        DateTime.now();

    final Duration difference =
        now.difference(date);

    if (difference.inSeconds < 60) {
      return 'Baru saja';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} menit lalu';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours} jam lalu';
    }

    if (difference.inDays < 7) {
      return '${difference.inDays} hari lalu';
    }

    final String day =
        date.day.toString().padLeft(2, '0');

    final String month =
        date.month.toString().padLeft(2, '0');

    final String year =
        date.year.toString();

    return '$day/$month/$year';
  }

  // ============================================================
  // ICON BERDASARKAN TYPE
  // ============================================================

  IconData _getIcon(String type) {
    switch (type) {
      case 'welcome':
        return Icons.waving_hand_outlined;

      case 'car_published':
        return Icons.directions_car_outlined;

      case 'favorite':
        return Icons.favorite;

      case 'sale':
        return Icons.sell_outlined;

      default:
        return Icons.notifications_outlined;
    }
  }

  Color _getIconColor(String type) {
    switch (type) {
      case 'favorite':
        return Colors.red;

      case 'car_published':
        return Colors.blue;

      case 'sale':
        return Colors.green;

      case 'welcome':
        return Colors.orange;

      default:
        return Colors.blue;
    }
  }

  // ============================================================
  // KONFIRMASI HAPUS SEMUA
  // ============================================================

  Future<void> _deleteAll() async {
    final bool? confirm =
        await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Hapus semua notifikasi?',
          ),
          content: const Text(
            'Semua notifikasi akan dihapus dan tidak dapat dikembalikan.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  false,
                );
              },
              child: const Text('Batal'),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(
                  context,
                  true,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text(
                'Hapus',
              ),
            ),
          ],
        );
      },
    );

    if (confirm != true) {
      return;
    }

    try {
      await _notificationService
          .deleteAllNotifications();

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Semua notifikasi berhasil dihapus.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menghapus notifikasi: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // TANDAI SEMUA
  // ============================================================

  Future<void> _markAllAsRead() async {
    try {
      await _notificationService
          .markAllAsRead();

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Semua notifikasi sudah dibaca.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Gagal memperbarui notifikasi: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // HAPUS SATU
  // ============================================================

  Future<void> _deleteOne(
    String notificationId,
  ) async {
    try {
      await _notificationService
          .deleteNotification(
        notificationId,
      );
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            'Gagal menghapus notifikasi: $e',
          ),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(
    BuildContext context,
  ) {
    return Scaffold(
      backgroundColor:
          const Color(0xfff7f8fa),

      appBar: AppBar(
        title: const Text(
          'Notifikasi',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),

        actions: [
          StreamBuilder<int>(
            stream: _notificationService
                .unreadCountStream(),

            builder: (
              context,
              snapshot,
            ) {
              final int count =
                  snapshot.data ?? 0;

              if (count == 0) {
                return const SizedBox();
              }

              return PopupMenuButton<String>(
                onSelected: (value) {
                  if (value ==
                      'read') {
                    _markAllAsRead();
                  }

                  if (value ==
                      'delete') {
                    _deleteAll();
                  }
                },
                itemBuilder: (context) => [
                  const PopupMenuItem(
                    value: 'read',
                    child: Row(
                      children: [
                        Icon(
                          Icons.done_all,
                          size: 20,
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Text(
                          'Tandai semua dibaca',
                        ),
                      ],
                    ),
                  ),
                  const PopupMenuItem(
                    value: 'delete',
                    child: Row(
                      children: [
                        Icon(
                          Icons.delete_outline,
                          size: 20,
                          color: Colors.red,
                        ),
                        SizedBox(
                          width: 10,
                        ),
                        Text(
                          'Hapus semua',
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),

      body: StreamBuilder<
          QuerySnapshot<
              Map<String, dynamic>>>(
        stream: _notificationService
            .notificationStream(),

        builder: (
          context,
          snapshot,
        ) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child:
                  CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding:
                    const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment:
                      MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      size: 60,
                      color: Colors.red,
                    ),
                    const SizedBox(
                      height: 16,
                    ),
                    const Text(
                      'Gagal memuat notifikasi',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                    const SizedBox(
                      height: 8,
                    ),
                    Text(
                      '${snapshot.error}',
                      textAlign:
                          TextAlign.center,
                      style: TextStyle(
                        color: Colors
                            .grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          final documents =
              snapshot.data?.docs ?? [];

          if (documents.isEmpty) {
            return _buildEmptyState();
          }

          return RefreshIndicator(
            onRefresh: () async {
              setState(() {});
            },

            child: ListView.builder(
              physics:
                  const AlwaysScrollableScrollPhysics(),

              padding:
                  const EdgeInsets.all(16),

              itemCount:
                  documents.length,

              itemBuilder:
                  (context, index) {
                final document =
                    documents[index];

                final data =
                    document.data();

                return _buildNotificationCard(
                  document.id,
                  data,
                );
              },
            ),
          );
        },
      ),
    );
  }

  // ============================================================
  // EMPTY STATE
  // ============================================================

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding:
            const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                color:
                    Colors.blue.shade50,
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons
                    .notifications_none_outlined,
                size: 55,
                color: Colors.blue,
              ),
            ),

            const SizedBox(
              height: 22,
            ),

            const Text(
              'Belum ada notifikasi',
              style: TextStyle(
                fontSize: 20,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(
              height: 8,
            ),

            Text(
              'Notifikasi tentang aktivitas akunmu akan muncul di sini.',
              textAlign:
                  TextAlign.center,
              style: TextStyle(
                color:
                    Colors.grey.shade600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============================================================
  // NOTIFICATION CARD
  // ============================================================

  Widget _buildNotificationCard(
    String id,
    Map<String, dynamic> data,
  ) {
    final String title =
        (data['title'] ?? 'Notifikasi')
            .toString();

    final String message =
        (data['message'] ?? '')
            .toString();

    final String type =
        (data['type'] ?? 'general')
            .toString();

    final bool isRead =
        data['isRead'] == true;

    final Timestamp? timestamp =
        data['createdAt']
            is Timestamp
        ? data['createdAt']
            as Timestamp
        : null;

    return Dismissible(
      key: ValueKey(id),

      direction:
          DismissDirection.endToStart,

      background: Container(
        margin:
            const EdgeInsets.only(
          bottom: 12,
        ),
        padding:
            const EdgeInsets.only(
          right: 24,
        ),
        alignment:
            Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red,
          borderRadius:
              BorderRadius.circular(16),
        ),
        child: const Icon(
          Icons.delete_outline,
          color: Colors.white,
          size: 28,
        ),
      ),

      onDismissed: (_) {
        _deleteOne(id);
      },

      child: Container(
        margin:
            const EdgeInsets.only(
          bottom: 12,
        ),

        decoration: BoxDecoration(
          color: isRead
              ? Colors.white
              : Colors.blue.shade50,

          borderRadius:
              BorderRadius.circular(16),

          border: Border.all(
            color: isRead
                ? Colors.grey.shade200
                : Colors.blue.shade100,
          ),
        ),

        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 10,
          ),

          leading: Container(
            width: 48,
            height: 48,
            decoration:
                BoxDecoration(
              color: _getIconColor(
                type,
              ).withValues(
                alpha: 0.12,
              ),
              borderRadius:
                  BorderRadius.circular(
                14,
              ),
            ),

            child: Icon(
              _getIcon(type),
              color:
                  _getIconColor(type),
            ),
          ),

          title: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontWeight: isRead
                        ? FontWeight.w600
                        : FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ),

              if (!isRead)
                Container(
                  width: 9,
                  height: 9,
                  decoration:
                      const BoxDecoration(
                    color: Colors.blue,
                    shape:
                        BoxShape.circle,
                  ),
                ),
            ],
          ),

          subtitle: Padding(
            padding:
                const EdgeInsets.only(
              top: 5,
            ),
            child: Column(
              crossAxisAlignment:
                  CrossAxisAlignment.start,
              children: [
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors
                        .grey.shade700,
                    height: 1.3,
                  ),
                ),

                const SizedBox(
                  height: 8,
                ),

                Text(
                  _formatTime(
                    timestamp,
                  ),
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors
                        .grey.shade500,
                  ),
                ),
              ],
            ),
          ),

          onTap: () async {
            if (!isRead) {
              await _notificationService
                  .markAsRead(id);
            }
          },

          trailing:
              PopupMenuButton<String>(
            onSelected: (value) async {
              if (value ==
                  'read') {
                await _notificationService
                    .markAsRead(id);
              }

              if (value ==
                  'delete') {
                await _deleteOne(id);
              }
            },

            itemBuilder:
                (context) => [
              if (!isRead)
                const PopupMenuItem(
                  value: 'read',
                  child: Row(
                    children: [
                      Icon(
                        Icons.done,
                        size: 20,
                      ),
                      SizedBox(
                        width: 10,
                      ),
                      Text(
                        'Tandai sudah dibaca',
                      ),
                    ],
                  ),
                ),

              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(
                      Icons
                          .delete_outline,
                      size: 20,
                      color: Colors.red,
                    ),
                    SizedBox(
                      width: 10,
                    ),
                    Text(
                      'Hapus',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}