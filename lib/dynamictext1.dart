import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class FixRichTextDemo extends StatefulWidget {
  const FixRichTextDemo({super.key});

  @override
  State<FixRichTextDemo> createState() => _FixRichTextDemoState();
}

class _FixRichTextDemoState extends State<FixRichTextDemo> {
  final List<TextSpan> _spans = [];

  @override
  void initState() {
    super.initState();
    // 一开始就加一段文字
    _spans.add(const TextSpan(
      text: '初始文字\n',
      style: TextStyle(fontSize: 16, color: Colors.black), // ✅ 必须给颜色
    ));
  }

  // 动态追加
  void _append() {
    _spans.add(const TextSpan(
      text: '✅ 追加成功！',
      style: TextStyle(fontSize: 16, color: Colors.blue),
    ));
    setState(() {  // ✅ 必须 setState

    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          children: [
            // ✅ 关键：根 TextSpan 一定要给 style
            Container(width: 500,height: 500,child: RichText(
              key: UniqueKey(),
              text: TextSpan(
                style: const TextStyle(
                  fontSize: 16,
                  color: Colors.black, // 超级重要
                ),
                children: _spans,
              ),
            ),)
            ,
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: _append,
              child: const Text('点击追加文本'),
            ),
          ],
        ),
      ),
    );
  }
}