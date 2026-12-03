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
  String mood;
  String text;
  DateTime date;

  DiaryEntry({
    required this.id,
    required this.mood,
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
          mood: item['mood'] ?? '😌',
          text: item['text'],
          date: DateTime.parse(item['date']),
        ),
      );
    }
    
    // 新しい日付順に並べ替え
    diaries.sort(
      (a, b) => b.date.compareTo(a.date),
    );

    setState(() {});
  }

  void addDiary(String mood, String text) {
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    final now = DateTime.now();
    final box = Hive.box('diaryBox');

    box.put(
      id,
      {
        'id': id,
        'mood': mood,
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
          mood: mood,
          text: text,
          date: now,
        ),
      );
    });
  }

//  Hive V0.2
  void editDiary(int index, String mood, String text) {
    final diary = diaries[index];
    final box = Hive.box('diaryBox');
    box.put(
      diary.id,
      {
        'id': diary.id,
        'mood': mood,
        'text': text,
        'date': diary.date.toIso8601String(),
      },
    );

    setState(() {
      diary.mood = mood;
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
    String initialMood = "😌",
    required Function(String, String) onSave,
  }) async {
    final controller = TextEditingController(
      text: initialText,
    );

    String selectedMood = initialMood;
    await showDialog(
      context: context,
      builder: (_) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text("日記"),
              content: Column(

                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 12),
                  TextField(
                    controller: controller,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      hintText: "今日の出来事を書いてください",
                    ),
                  ),

                  DropdownButton<String>(
                    value: selectedMood,
                    isExpanded: true,
                    items: const [
                      DropdownMenuItem(
                        value: "😊",
                        child: Text("😊 良い"),
                      ),
                      DropdownMenuItem(
                        value: "😌",
                        child: Text("😌 普通"),
                      ),
                      DropdownMenuItem(
                        value: "😢",
                        child: Text("😢 悲しい"),
                      ),
                      DropdownMenuItem(
                        value: "😡",
                        child: Text("😡 怒った"),
                      ),
                    ],
                    onChanged: (value) {
                      setDialogState(() {
                        selectedMood = value!;
                      });
                    },
                  ),

                ],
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
                    onSave(
                      selectedMood,
                      controller.text,
                    );
                    Navigator.pop(context);
                  },
                  child: const Text("保存"),
                ),
              ],
            );
          },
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
          // 日記の感情に応じてカードの色を変更
          Color cardColor;

          switch (diary.mood) {
            case "😊":
              cardColor = Colors.green.shade100;
              break;

            case "😌":
              cardColor = Colors.blue.shade100;
              break;

            case "😢":
              cardColor = Colors.purple.shade100;
              break;

            case "😡":
              cardColor = Colors.red.shade100;
              break;

            default:
              cardColor = Colors.grey.shade100;
          }

          return Card(
            color: cardColor,
            elevation: 3,
            margin: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6
            ),
            child: ListTile(
              title: Text(
                "${diary.text} ${diary.mood}",
              ),
              subtitle: Text(
                "${diary.date.year}/${diary.date.month}/${diary.date.day}",
              ),
              onTap: () {
                showDiaryDialog(
                  initialText: diary.text,
                  initialMood: diary.mood,
                  onSave: (mood, text) {
                    editDiary(index, mood, text);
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
