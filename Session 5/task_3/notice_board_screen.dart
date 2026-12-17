
import 'package:flutter/material.dart';
import 'notice_form_screen.dart';

class Notice {
  final int id;
  final String title;
  final String body;

  Notice({
    required this.id,
    required this.title,
    required this.body,
  });

  factory Notice.fromJson(Map<String, dynamic> json) {
    return Notice(
      id: json['id'],
      title: json['title'],
      body: json['body'],
    );
  }
}

class NoticeBoardScreen extends StatefulWidget {
  const NoticeBoardScreen({super.key});

  @override
  State<NoticeBoardScreen> createState() => _NoticeBoardScreenState();
}

class _NoticeBoardScreenState extends State<NoticeBoardScreen> {
  final List<Notice> notices = [
    Notice(
      id: 1,
      title: 'Society Meeting',
      body: 'Meeting will be held on Sunday.',
    ),
    Notice(
      id: 2,
      title: 'Water Supply',
      body: 'Water supply will be unavailable tomorrow.',
    ),
    Notice(
      id: 3,
      title: 'Cleanliness Drive',
      body: 'All members are requested to join the cleanliness drive.',
    ),
  ];

  Future<void> openNoticeForm() async {
    final newNotice = await Navigator.push<Notice>(
      context,
      MaterialPageRoute(
        builder: (context) => const NoticeFormScreen(),
      ),
    );

    if (newNotice != null) {
      setState(() {
        notices.insert(0, newNotice);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Society Notice Board'),
        backgroundColor: Colors.green,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            onPressed: openNoticeForm,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: ListView.builder(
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
    );
  }
}
