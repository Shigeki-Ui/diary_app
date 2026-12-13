import 'package:flutter/material.dart';

class DiaryDialog {
  static Future<void> show({
    required BuildContext context,
    String initialMood = "😌",
    String initialText = "",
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
          builder: (
            context,
            setDialogState,
          ) {
            return AlertDialog(
              title: const Text("日記"),

              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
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

                  const SizedBox(
                    height: 12,
                  ),

                  TextField(
                    controller: controller,
                    maxLines: 5,
                    decoration: const InputDecoration(
                      hintText:
                          "今日の出来事を書いてください",
                    ),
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
}