import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import 'appendtext/appendtext.dart';

class Appendtext extends StatefulWidget {
  const Appendtext({super.key});

  @override
  State<Appendtext> createState() => _AppendtextState();
}

class _AppendtextState extends State<Appendtext> {
  String text = """
  这是一段非常长的文本，用来测试在 Flutter 中使用 CustomPainter 实现高性能的、增量更新的文本流组件。它模仿了 AI 打字机效果或聊天气泡，每追加一个字，系统会自动计算剩余宽度。一旦超过最大宽度，它就会优雅地换行，并将之前的行固化，从而在 setState 时跳过旧行的布局计算。对于 VLL 项目中的高频字幕显示，这是一个完美的优化方案。
  这是一段非常长的文本，用来测试在 Flutter 中使用 CustomPainter 实现高性能的、增量更新的文本流组件。它模仿了 AI 打字机效果或聊天气泡，每追加一个字，系统会自动计算剩余宽度。一旦超过最大宽度，它就会优雅地换行，并将之前的行固化，从而在 setState 时跳过旧行的布局计算。对于 VLL 项目中的高频字幕显示，这是一个完美的优化方案。
  这是一段非常长的文本，用来测试在 Flutter 中使用 CustomPainter 实现高性能的、增量更新的文本流组件。它模仿了 AI 打字机效果或聊天气泡，每追加一个字，系统会自动计算剩余宽度。一旦超过最大宽度，它就会优雅地换行，并将之前的行固化，从而在 setState 时跳过旧行的布局计算。对于 VLL 项目中的高频字幕显示，这是一个完美的优化方案。
  这是一段非常长的文本，用来测试在 Flutter 中使用 CustomPainter 实现高性能的、增量更新的文本流组件。它模仿了 AI 打字机效果或聊天气泡，每追加一个字，系统会自动计算剩余宽度。一旦超过最大宽度，它就会优雅地换行，并将之前的行固化，从而在 setState 时跳过旧行的布局计算。对于 VLL 项目中的高频字幕显示，这是一个完美的优化方案。
  这是一段非常长的文本，用来测试在 Flutter 中使用 CustomPainter 实现高性能的、增量更新的文本流组件。它模仿了 AI 打字机效果或聊天气泡，每追加一个字，系统会自动计算剩余宽度。一旦超过最大宽度，它就会优雅地换行，并将之前的行固化，从而在 setState 时跳过旧行的布局计算。对于 VLL 项目中的高频字幕显示，这是一个完美的优化方案。
  这是一段非常长的文本，用来测试在 Flutter 中使用 CustomPainter 实现高性能的、增量更新的文本流组件。它模仿了 AI 打字机效果或聊天气泡，每追加一个字，系统会自动计算剩余宽度。一旦超过最大宽度，它就会优雅地换行，并将之前的行固化，从而在 setState 时跳过旧行的布局计算。对于 VLL 项目中的高频字幕显示，这是一个完美的优化方案。
  这是一段非常长的文本，用来测试在 Flutter 中使用 CustomPainter 实现高性能的、增量更新的文本流组件。它模仿了 AI 打字机效果或聊天气泡，每追加一个字，系统会自动计算剩余宽度。一旦超过最大宽度，它就会优雅地换行，并将之前的行固化，从而在 setState 时跳过旧行的布局计算。对于 VLL 项目中的高频字幕显示，这是一个完美的优化方案。
  这是一段非常长的文本，用来测试在 Flutter 中使用 CustomPainter 实现高性能的、增量更新的文本流组件。它模仿了 AI 打字机效果或聊天气泡，每追加一个字，系统会自动计算剩余宽度。一旦超过最大宽度，它就会优雅地换行，并将之前的行固化，从而在 setState 时跳过旧行的布局计算。对于 VLL 项目中的高频字幕显示，这是一个完美的优化方案。
  这是一段非常长的文本，用来测试在 Flutter 中使用 CustomPainter 实现高性能的、增量更新的文本流组件。它模仿了 AI 打字机效果或聊天气泡，每追加一个字，系统会自动计算剩余宽度。一旦超过最大宽度，它就会优雅地换行，并将之前的行固化，从而在 setState 时跳过旧行的布局计算。对于 VLL 项目中的高频字幕显示，这是一个完美的优化方案。
  """;
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: IncrementalTextFlowWidget(
          maxWidth: 320, // 限制宽度测试换行
          textToStream: text,
          charInterval: Duration(milliseconds: 30), // 设置打字速度
          textStyle: TextStyle(fontSize: 16, color: Colors.black87),
        ),
      ),
    );
  }
}
