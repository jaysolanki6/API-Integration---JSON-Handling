
import 'package:flutter/material.dart';

import 'notice_api.dart';
import 'notice_form_screen.dart';
import 'api_client.dart';
import 'notice_db.dart';

class NoticeBoardScreen extends StatefulWidget {
  const NoticeBoardScreen({super.key});

  @override
  State<NoticeBoardScreen> createState() =>
      _NoticeBoardScreenState();
}

class _NoticeBoardScreenState extends State<NoticeBoardScreen> {
  List<Notice> notices = [];

  final List<Notice> postedNotices = [];

  bool isLoading = true;
  bool isSyncing = false;

  String? errorMessage;
  String? offlineMessage;

  DateTime? lastSynced;

  int selectedTower = 1;

  @override
  void initState() {
    super.initState();
    loadNotices(1);
  }

  String formatDateTime(DateTime dateTime) {
    final date =
        '${dateTime.day.toString().padLeft(2, '0')}/'
        '${dateTime.month.toString().padLeft(2, '0')}/'
        '${dateTime.year}';

    final time =
        '${dateTime.hour.toString().padLeft(2, '0')}:'
        '${dateTime.minute.toString().padLeft(2, '0')}';

    return '$date $time';
  }

  Future<void> loadNotices(int userId) async {
    setState(() {
      selectedTower = userId;
      isLoading = true;
      errorMessage = null;
      offlineMessage = null;
    });

    try {
      final result = await fetchNotices(userId);

      await NoticeDB.saveTower(userId, result);

      final savedAt = await NoticeDB.loadTowerSavedAt(userId);

      if (!mounted) return;

      setState(() {
        notices = [...postedNotices, ...result];
        lastSynced = savedAt;
        isLoading = false;
      });
    } on ApiException catch (e) {
      try {
        final savedNotices = await NoticeDB.loadTower(userId);
        final savedAt = await NoticeDB.loadTowerSavedAt(userId);

        if (!mounted) return;

        if (savedNotices.isNotEmpty) {
          setState(() {
            notices = [...postedNotices, ...savedNotices];
            lastSynced = savedAt;
            isLoading = false;

            offlineMessage =
                'Offline: showing notices saved on '
                '${savedAt != null ? formatDateTime(savedAt) : 'unknown date'}';
          });
        } else {
          setState(() {
            notices = [...postedNotices];
            errorMessage = e.message;
            isLoading = false;
          });
        }
      } catch (dbError) {
        if (!mounted) return;

        setState(() {
          notices = [...postedNotices];
          errorMessage = e.message;
          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Something went wrong. Please try again.';
        isLoading = false;
      });
    }
  }

  // Refresh and sync the selected tower.
  Future<void> syncSelectedTower() async {
    if (isSyncing) return;

    setState(() {
      isSyncing = true;
    });

    try {
      // Fetch fresh notices from API.
      final result = await fetchNotices(selectedTower);

      // Replace old database rows with fresh notices.
      await NoticeDB.saveTower(selectedTower, result);

      // Read the saved date from database.
      final savedAt =
          await NoticeDB.loadTowerSavedAt(selectedTower);

      if (!mounted) return;

      setState(() {
        notices = [...postedNotices, ...result];
        lastSynced = savedAt;
        offlineMessage = null;
        errorMessage = null;
        isSyncing = false;
      });
    } catch (e) {
      if (!mounted) return;

      // Keep existing notices and last synced time unchanged.
      setState(() {
        isSyncing = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Could not sync. Showing saved notices.',
          ),
        ),
      );
    }
  }

  Future<void> openNoticeForm() async {
    final newNotice = await Navigator.push<Notice>(
      context,
      MaterialPageRoute(
        builder: (context) => const NoticeFormScreen(),
      ),
    );

    if (!mounted) return;

    if (newNotice != null) {
      setState(() {
        postedNotices.insert(0, newNotice);
        notices.insert(0, newNotice);
      });
    }
  }

  Widget towerButton(String title, int towerId) {
    final bool isSelected = selectedTower == towerId;

    return OutlinedButton(
      onPressed: isLoading || isSyncing
          ? null
          : () => loadNotices(towerId),
      style: OutlinedButton.styleFrom(
        backgroundColor:
            isSelected ? Colors.blue : Colors.transparent,
        foregroundColor:
            isSelected ? Colors.white : Colors.blue,
        side: BorderSide(
          color: isSelected ? Colors.blue : Colors.grey,
          width: 1.5,
        ),
      ),
      child: Text(title),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Green Valley Society'),
        actions: [
          IconButton(
            tooltip: 'Sync selected tower',
            onPressed: isLoading || isSyncing
                ? null
                : syncSelectedTower,
            icon: isSyncing
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: openNoticeForm,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 12),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              towerButton('Tower A', 1),
              towerButton('Tower B', 2),
              towerButton('Tower C', 3),
            ],
          ),

          const SizedBox(height: 8),

          // Last synced time from SQLite.
          if (lastSynced != null)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'Last synced: ${formatDateTime(lastSynced!)}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w500,
                    color: Colors.green,
                  ),
                ),
              ),
            ),

          // Offline banner.
          if (offlineMessage != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 6,
              ),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.shade100,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                offlineMessage!,
                style: const TextStyle(
                  color: Colors.deepOrange,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

          if (isLoading)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(),
              ),
            )
          else if (errorMessage != null)
            Expanded(
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      errorMessage!,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: () => loadNotices(selectedTower),
                      child: const Text('Try again'),
                    ),
                  ],
                ),
              ),
            )
          else
            Expanded(
              child: notices.isEmpty
                  ? const Center(
                      child: Text('No notices found'),
                    )
                  : ListView.builder(
                      itemCount: notices.length,
                      itemBuilder: (context, index) {
                        final notice = notices[index];

                        return Card(
                          margin: const EdgeInsets.all(10),
                          child: ListTile(
                            leading: CircleAvatar(
                              child: Text('${notice.id}'),
                            ),
                            title: Text(notice.title),
                            subtitle: Text(notice.body),
                          ),
                        );
                      },
                    ),
            ),
        ],
      ),
    );
  }
}
