import 'package:flutter/material.dart';

// 定义每一行文本的数据结构，包含它的 TextPainter 和在画布上的坐标
class TextLineCache {
  final TextPainter painter;
  final Offset offset;

  TextLineCache({required this.painter, required this.offset});
}

class IncrementalTextFlowPainter extends CustomPainter {
  // 核心数据：已经布局好的旧行 (Cached Layers)
  final List<TextLineCache> fixedLines;

  // 核心数据：当前正在追加的文字
  final TextPainter activePainter;

  // 布局参数
  final double lineHeight; // 行高
  final double maxWidth;   // 画布最大宽度
  final Color activeColor; // 正在追加的文字颜色

  IncrementalTextFlowPainter({
    required this.fixedLines,
    required this.activePainter,
    required this.lineHeight,
    required this.maxWidth,
    this.activeColor = Colors.blue,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // 设置画笔的防锯齿
    final paint = Paint()..isAntiAlias = true;

    // 1. 绘制所有已经确定的、静态的行 (零布局开销)
    for (var line in fixedLines) {
      line.painter.paint(canvas, line.offset);
    }

    // 2. 绘制正在动态追加的文字
    // 计算当前动态行的纵坐标 (Y轴)
    double currentY = fixedLines.length * lineHeight;

    // 计算当前动态行的横坐标 (X轴)
    // 假设动态文字总是紧跟在这一行的最左侧
    // 如果你要实现“同一个 RichText 内部追加”，这里需要传入前一段文字的宽度
    Offset activeOffset = Offset(0, currentY);

    // 给动态文字增加一个高亮效果 (可选)
    // canvas.drawRect(
    //   Rect.fromLTWH(activeOffset.dx, activeOffset.dy, activePainter.width, activePainter.height),
    //   paint..color = activeColor.withOpacity(0.1),
    // );

    // 绘制动态文字
    activePainter.paint(canvas, activeOffset);
  }

  // 3. 性能优化关键：只有在数据真正改变时才重绘
  @override
  bool shouldRepaint(covariant IncrementalTextFlowPainter oldDelegate) {
    // 1. 检查固定的行数是否变了
    if (oldDelegate.fixedLines.length != fixedLines.length) return true;

    // 2. 检查动态文字的内容是否变了
    // 注意：在 CustomPainter 里，老 delegate 的数据常常已经被系统修改，
    // 所以这里的对比可能不完全可靠。最稳妥的办法是把文字内容存成 String 传进来对比。
    // 这里我们假设 TextPainter 的内部状态变了
    return true; // 暂时总是重绘以保证效果，后续优化需要传入原始 String 进行对比
  }
}


class IncrementalTextFlowWidget extends StatefulWidget {
  final String textToStream;   // 要一行一行显示的完整文本
  final TextStyle textStyle;    // 字体样式
  final double maxWidth;       // 容器最大宽度
  final Duration charInterval; // 每个字显示的时间间隔

  const IncrementalTextFlowWidget({
    Key? key,
    required this.textToStream,
    this.textStyle = const TextStyle(fontSize: 16, color: Colors.black87),
    this.maxWidth = 300,
    this.charInterval = const Duration(milliseconds: 50),
  }) : super(key: key);

  @override
  _IncrementalTextFlowWidgetState createState() => _IncrementalTextFlowWidgetState();
}

class _IncrementalTextFlowWidgetState extends State<IncrementalTextFlowWidget> {
  final ScrollController _scrollController = ScrollController();
  List<TextLineCache> _fixedLines = [];
  String _activeString = "";
  int _charIndex = 0;
  late TextPainter _activePainter;
  late double _lineHeight;

  @override
  void initState() {
    super.initState();
    _activePainter = TextPainter(textDirection: TextDirection.ltr, maxLines: 1);

    // 初始化行高计算
    _activePainter.text = TextSpan(text: "H", style: widget.textStyle);
    _activePainter.layout();
    _lineHeight = _activePainter.preferredLineHeight;

    _startStreaming();
  }

  // 核心滚动逻辑：在下一帧渲染完成后，滚动到底部
  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 100),
        curve: Curves.easeOut,
      );
    }
  }

  void _startStreaming() async {
    while (_charIndex < widget.textToStream.length) {
      await Future.delayed(widget.charInterval);
      if (!mounted) return;

      setState(() {
        String nextChar = widget.textToStream[_charIndex];
        _charIndex++;

        String testString = _activeString + nextChar;
        _activePainter.text = TextSpan(text: testString, style: widget.textStyle);
        _activePainter.layout(maxWidth: widget.maxWidth);

        if (_activePainter.didExceedMaxLines || _activePainter.width > widget.maxWidth) {
          final staticPainter = TextPainter(
            text: TextSpan(text: _activeString, style: widget.textStyle),
            textDirection: TextDirection.ltr,
          )..layout();

          Offset offset = Offset(0, _fixedLines.length * _lineHeight);
          _fixedLines.add(TextLineCache(painter: staticPainter, offset: offset));

          _activeString = nextChar;
          _activePainter.text = TextSpan(text: _activeString, style: widget.textStyle);
          _activePainter.layout();
        } else {
          _activeString = testString;
        }
      });

      // 每次更新内容后，尝试滚动
      // 使用 WidgetsBinding 确保在绘制完成后执行滚动
      WidgetsBinding.instance.addPostFrameCallback((_) => _scrollToBottom());
    }
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // 计算当前画布的总高度
    double totalHeight = (_fixedLines.length + 1) * _lineHeight;

    return SingleChildScrollView(
      controller: _scrollController,
      child: CustomPaint(
        // 指定画布的大小，这样 SingleChildScrollView 才知道滚动的范围
        size: Size(widget.maxWidth, totalHeight),
        painter: IncrementalTextFlowPainter(
          fixedLines: _fixedLines,
          activePainter: _activePainter,
          lineHeight: _lineHeight,
          maxWidth: widget.maxWidth,
        ),
      ),
    );
  }
}

// class _IncrementalTextFlowWidgetState extends State<IncrementalTextFlowWidget> {
//   // 1. 状态维护
//   List<TextLineCache> _fixedLines = [];
//   String _activeString = "";     // 当前动态行的文本内容
//   int _charIndex = 0;            // 当前打字机效果显示的索引
//   late TextPainter _activePainter; // 当前动态行的 TextPainter
//   late double _lineHeight;       // 缓存行高
//
//   @override
//   void initState() {
//     super.initState();
//
//     // 初始化 TextPainter
//     _activePainter = TextPainter(
//       textDirection: TextDirection.ltr,
//       maxLines: 1, // 动态行必须是单行
//     );
//
//     // 计算行高
//     _activePainter.text = TextSpan(text: "H", style: widget.textStyle);
//     _activePainter.layout();
//     _lineHeight = _activePainter.preferredLineHeight;
//
//     // 开启打字机效果循环
//     _startStreaming();
//   }
//
//   void _startStreaming() async {
//     while (_charIndex < widget.textToStream.length) {
//       // 模拟逐个追加文字
//       await Future.delayed(widget.charInterval);
//
//       if (!mounted) return;
//
//       setState(() {
//         String nextChar = widget.textToStream[_charIndex];
//         _charIndex++;
//
//         // --- 核心布局算法 ---
//
//         // 1. 尝试将新字加入动态行
//         String testString = _activeString + nextChar;
//         _activePainter.text = TextSpan(text: testString, style: widget.textStyle);
//
//         // 2. 进行一次单行的 layout 计算 (低成本)
//         _activePainter.layout(maxWidth: widget.maxWidth);
//
//         // 3. 检查是否越界
//         if (_activePainter.didExceedMaxLines || _activePainter.width > widget.maxWidth) {
//           // 越界了！将当前的 _activeString 固化为一行
//
//           // A. 重新创建一个专门用于静态存储的 TextPainter (避免后续修改影响旧行)
//           final staticPainter = TextPainter(
//             text: TextSpan(text: _activeString, style: widget.textStyle),
//             textDirection: TextDirection.ltr,
//           )..layout();
//
//           // B. 计算它的坐标
//           Offset offset = Offset(0, _fixedLines.length * _lineHeight);
//
//           // C. 加入缓存列表
//           _fixedLines.add(TextLineCache(painter: staticPainter, offset: offset));
//
//           // D. 清空动态行，并将新字作为新一行的开头
//           _activeString = nextChar;
//           _activePainter.text = TextSpan(text: _activeString, style: widget.textStyle);
//           _activePainter.layout(); // 再次布局确保新一行的正确
//         } else {
//           // 没越界，继续追加
//           _activeString = testString;
//         }
//         // --- 算法结束 ---
//       });
//     }
//   }
//
//   @override
//   void dispose() {
//     // 销毁所有缓存的 TextPainter，防止内存泄漏
//     for (var line in _fixedLines) {
//       // 在一些特定 Flutter 版本可能需要手动 dispose，通常由 GC 处理
//     }
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       color: Colors.white,
//       padding: EdgeInsets.all(10),
//       child: CustomPaint(
//         // 传入当前状态
//         painter: IncrementalTextFlowPainter(
//           fixedLines: _fixedLines,
//           activePainter: _activePainter,
//           lineHeight: _lineHeight,
//           maxWidth: widget.maxWidth,
//           activeColor: Colors.blue,
//         ),
//         // size: Size(widget.maxWidth, (_fixedLines.length + 1) * _lineHeight), // 如果需要固定画布大小
//       ),
//     );
//   }
// }