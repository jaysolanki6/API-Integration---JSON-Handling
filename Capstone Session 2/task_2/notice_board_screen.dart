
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
  String? errorMessage;
  String? offlineMessage;

  int selectedTower = 1;

  @override
  void initState() {
    super.initState();
    loadNotices(1);
  }

  Future<void> loadNotices(int userId) async {
    setState(() {
      selectedTower = userId;
      isLoading = true;
      errorMessage = null;
      offlineMessage = null;
    });

    try {
      // First try to fetch notices from API.
      final result = await fetchNotices(userId);

      // Save successful API response into SQLite.
      await NoticeDB.saveTower(userId, result);

      if (!mounted) return;

      setState(() {
        notices = [...postedNotices, ...result];
        isLoading = false;
      });
    } on ApiException catch (e) {
      // If API fails, try loading saved notices from SQLite.
      try {
        final savedNotices = await NoticeDB.loadTower(userId);

        if (!mounted) return;

        if (savedNotices.isNotEmpty) {
          final savedAt = await NoticeDB.loadTowerSavedAt(userId);

          if (!mounted) return;

          setState(() {
            notices = [...postedNotices, ...savedNotices];
            isLoading = false;

            if (savedAt != null) {
              final date =
                  '${savedAt.day.toString().padLeft(2, '0')}/'
                  '${savedAt.month.toString().padLeft(2, '0')}/'
                  '${savedAt.year}';

              offlineMessage =
                  'Offline: showing notices saved on $date';
            } else {
              offlineMessage =
                  'Offline: showing saved notices';
            }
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
        notices = [...postedNotices];
        errorMessage = 'Something went wrong. Please try again.';
        isLoading = false;
      });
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
      onPressed: isLoading ? null : () => loadNotices(towerId),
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
            onPressed: isLoading
                ? null
                : () => loadNotices(selectedTower),
            icon: const Icon(Icons.refresh),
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

          const SizedBox(height: 12),

          // Offline banner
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

          // Loading state
          if (isLoading)
            const Expanded(
              child: Center(
                child: CircularProgressIndicator(),
              ),
            )

          // Error state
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

          // Notices list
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
