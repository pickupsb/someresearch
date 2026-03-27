import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:youtube_explode_dart/youtube_explode_dart.dart';
import 'package:youtube_transcript_api/youtube_transcript_api.dart';

class Captainpage extends StatefulWidget {
  const Captainpage({super.key});

  @override
  State<Captainpage> createState() => _CaptainpageState();
}

class _CaptainpageState extends State<Captainpage> {
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold();
  }
  getcaptain() async {
    final api = YouTubeTranscriptApi();

    try {
      // Fetch transcript for a video
      final transcript = await api.fetch('dQw4w9WgXcQ'
        ,languages: ['de', 'en'],
      );

      // Print each snippet
      for (var snippet in transcript) {
        print('[${snippet.start}] ${snippet.text}');
      }
    } finally {
      api.dispose();
    }
  }


}
