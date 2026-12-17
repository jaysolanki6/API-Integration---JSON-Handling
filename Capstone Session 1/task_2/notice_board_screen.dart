
import 'package:flutter/material.dart';
import 'notice_api.dart';
import 'notice_form_screen.dart';
import 'api_client.dart';

class NoticeBoardScreen extends StatefulWidget {
  const NoticeBoardScreen({super.key});

  @override
  State<NoticeBoardScreen> createState() =>
      _NoticeBoardScreenState();
}

class _NoticeBoardScreenState extends State<NoticeBoardScreen> {
  List<Notice> notices = [];
  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadNotices();
  }

  Future<void> loadNotices() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    try {
      final result = await fetchNotices(1);

      if (!mounted) return;

      setState(() {
        notices = result;
        isLoading = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.message;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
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
        notices.insert(0, newNotice);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Green Valley Society'),
        actions: [
          IconButton(
            onPressed: loadNotices,
            icon: const Icon(Icons.refresh),
          ),
          IconButton(
            onPressed: openNoticeForm,
            icon: const Icon(Icons.add),
          ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : errorMessage != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: loadNotices,
                        child: const Text('Try again'),
                      ),
                    ],
                  ),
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
    );
  }
}
