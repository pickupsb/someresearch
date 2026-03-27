import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

class DynamicClickableText extends StatefulWidget {
  const DynamicClickableText({super.key});

  @override
  State<DynamicClickableText> createState() => _DynamicClickableTextState();
}

class _DynamicClickableTextState extends State<DynamicClickableText> {
  // 存储所有文本片段（可动态追加）
  final List<TextSpan> _spans = [];
  final TapGestureRecognizer _tapRecognizer = TapGestureRecognizer();

  @override
  void initState() {
    super.initState();
    // 初始化一段文本
    _spans.add(const TextSpan(
      text: '初始文本：',
      style: TextStyle(color: Colors.black, fontSize: 16),
    ));
    // 初始化可点击文本
    _spans.add(TextSpan(
      text: '点击我',
      style: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
      recognizer: _tapRecognizer
        ..onTap = () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('点击了可点击文本')),
          );
        },
    ));
  }

  @override
  void dispose() {
    _tapRecognizer.dispose(); // 必须释放，防止内存泄漏
    super.dispose();
  }

  // 动态追加文本（可点击/不可点击）
  void _appendText(String text, {bool isClickable = false}) {
    // setState(() {
      if (isClickable) {
        _spans.add(TextSpan(
          text: text,
          style: const TextStyle(color: Colors.blue, decoration: TextDecoration.underline),
          recognizer: TapGestureRecognizer()
            ..onTap = () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('点击了：$text')),
              );
            },
        ));
        setState(() {

        });
      } else {
        _spans.add(TextSpan(
          text: text,
          style: const TextStyle(color: Colors.black, fontSize: 16),
        ));
      }
    // });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('动态可点击文本')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 渲染富文本
            RichText(
              text: TextSpan(children: _spans),
            ),
            const SizedBox(height: 20),
            // 追加按钮
            ElevatedButton(
              onPressed: () => _appendText(' 新普通文本'),
              child: const Text('追加普通文本'),
            ),
            ElevatedButton(
              onPressed: () => _appendText(' 新可点击文本', isClickable: true),
              child: const Text('追加可点击文本'),
            ),
          ],
        ),
      ),
    );
  }
}