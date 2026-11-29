import 'package:material_ui/material_ui.dart';
import 'package:hive_flutter/hive_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Hive.initFlutter();
  await Hive.openBox('diaryBox');

//  Hive V0.2
//  final box = Hive.box('diaryBox');
//  await box.put('test', 'こんにちはHive');
//  print(box.get('test'));

  runApp(const MyApp());
}

// Hive V0.2
class DiaryEntry {
  String id;
  String text;
  DateTime date;

  DiaryEntry({
    required this.id,
    required this.text,
    required this.date,
  });
}
//

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Diary App',
      theme: ThemeData(
        colorSchemeSeed: Colors.brown,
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

  @override
  void initState() {
    super.initState();
    loadDiaries();
  }

//Hive V0.2
  void loadDiaries() {
    final box = Hive.box('diaryBox');
    final items = box.values.toList();

    // HiveV0.2 Debug
    //box.clear();
    //print(box.values.toList());
    //print(box.toMap());
    //
    diaries.clear();

    for (var item in items) {
      diaries.add(
        DiaryEntry(
          id: item['id'],
          text: item['text'],
          date: DateTime.parse(item['date']),
        ),
      );
    }
    setState(() {});
  }

  void addDiary(String text) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final now = DateTime.now();
    final box = Hive.box('diaryBox');

    box.put(
      id,
      {
        'id': id,
        'text': text,
        'date': now.toIso8601String(),
      }
    );
//
    setState(() {
      diaries.insert(
        0,
        DiaryEntry(
          id: id,
          text: text,
          date: now,
        ),
      );
    });
  }

//  Hive V0.2
  void editDiary(int index, String text) {
    final diary = diaries[index];
    final box = Hive.box('diaryBox');
    box.put(
      diary.id,
      {
        'id': diary.id,
        'text': text,
        'date': diary.date.toIso8601String(),
      },
    );

    setState(() {
      diary.text = text;
    });
  }

  void deleteDiary(int index) {
    final diary = diaries[index];
    final box = Hive.box('diaryBox');

    box.delete(diary.id);
    
    setState(() {
      diaries.removeAt(index);
    });
  }
//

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
        backgroundColor:Theme.of(context).colorScheme.primary, 
        foregroundColor: Colors.white,
        title: const Text("日記アプリ"),
      ),
      body: ListView.builder(
        itemCount: diaries.length,
        itemBuilder: (context, index) {
          final diary = diaries[index];

          return Card(
            elevation: 3,
            margin: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6
            ),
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
              onLongPress: () async {
                final result = await showDialog<bool>(
                  context: context,
                  builder: (context) {
                    return AlertDialog(
                      title: const Text("削除確認"),
                      content: const Text("この日記を削除しますか？"),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context, false);
                          },
                          child: const Text("キャンセル"),
                        ),
                        ElevatedButton(
                          onPressed: () {
                            Navigator.pop(context, true);
                          },
                          child: const Text("削除"),
                        ),
                      ],
                    );
                  },
                );
                if (result == true) {
                  deleteDiary(index);
                }
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Theme.of(context).colorScheme.primary,
        foregroundColor: Colors.white,
        onPressed: () {
          showDiaryDialog(
            onSave: addDiary,
          );
        },
        child: const Icon(Icons.edit),
      ),
    );
  }
}
