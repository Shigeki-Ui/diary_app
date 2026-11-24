import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class DiaryEntry {
  String text;
  DateTime date;

  DiaryEntry({
    required this.text,
    required this.date,
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Diary App',
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
      ),
      home: const DiaryHomePage(),
    );
  }
}

class DiaryHomePage extends StatefulWidget {
  const DiaryHomePage({super.key});

  @override
  State<DiaryHomePage> createState() => _DiaryHomePageState();
}

class _DiaryHomePageState extends State<DiaryHomePage> {
  final List<DiaryEntry> diaries = [];

  void addDiary(String text) {
    setState(() {
      diaries.insert(
        0,
        DiaryEntry(
          text: text,
          date: DateTime.now(),
        ),
      );
    });
  }

  void editDiary(int index, String text) {
    setState(() {
      diaries[index].text = text;
    });
  }

  Future<void> showDiaryDialog({
    String initialText = "",
    required Function(String) onSave,
  }) async {
    final controller = TextEditingController(
      text: initialText,
    );

    await showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("日記"),
          content: TextField(
            controller: controller,
            maxLines: 5,
            decoration: const InputDecoration(
              hintText: "今日の出来事を書いてください",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text("キャンセル"),
            ),
            ElevatedButton(
              onPressed: () {
                onSave(controller.text);
                Navigator.pop(context);
              },
              child: const Text("保存"),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("日記アプリ"),
      ),
      body: ListView.builder(
        itemCount: diaries.length,
        itemBuilder: (context, index) {
          final diary = diaries[index];

          return Card(
            margin: const EdgeInsets.all(8),
            child: ListTile(
              title: Text(diary.text),
              subtitle: Text(
                "${diary.date.year}/${diary.date.month}/${diary.date.day}",
              ),
              onTap: () {
                showDiaryDialog(
                  initialText: diary.text,
                  onSave: (text) {
                    editDiary(index, text);
                  },
                );
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDiaryDialog(
            onSave: addDiary,
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
