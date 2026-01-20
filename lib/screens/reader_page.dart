import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/page_model.dart';

class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key});

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  final PageController _pageController = PageController();
  final FlutterTts flutterTts = FlutterTts();

  int currentPage = 0;
  double fontSize = 18;
  bool isSpeaking = false;

  final List<PageModel> pages = [
    PageModel(
      pageNo: 1,
      text:
          "Flutter is an open source UI framework developed by Google. It allows developers to build beautiful applications for mobile, web, and desktop using a single codebase.",
    ),
    PageModel(
      pageNo: 2,
      text:
          "Flutter uses the Dart programming language. It supports hot reload, expressive UI, and native performance which makes development faster and easier.",
    ),
    PageModel(
      pageNo: 3,
      text:
          "Text to speech helps users listen to the content. This is very useful for accessibility, learning, and reading long articles hands free.",
    ),
     PageModel(
    pageNo: 4,
    text:
        "ফ্লাটার হলো গুগলের তৈরি একটি ওপেন সোর্স ইউআই ফ্রেমওয়ার্ক। এটি দিয়ে অ্যান্ড্রয়েড, আইওএস এবং ওয়েব অ্যাপ তৈরি করা যায়।",
  ),
  ];

  @override
  void initState() {
    super.initState();
    initTts();
  }

  Future<void> initTts() async {
    await flutterTts.setEngine("com.google.android.tts");
    await flutterTts.setLanguage("en-US");
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.setPitch(1.0);
    await flutterTts.setVolume(1.0);
  }

  Future<void> speakPage() async {
    await flutterTts.stop();
    await flutterTts.speak(pages[currentPage].text);
    setState(() => isSpeaking = true);
  }

  Future<void> stopSpeaking() async {
    await flutterTts.stop();
    setState(() => isSpeaking = false);
  }

  @override
  void dispose() {
    flutterTts.stop();
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Page ${currentPage + 1}"),
        actions: [
          IconButton(
            icon: const Icon(Icons.text_decrease),
            onPressed: () {
              setState(() {
                if (fontSize > 12) fontSize -= 2;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.text_increase),
            onPressed: () {
              setState(() {
                if (fontSize < 32) fontSize += 2;
              });
            },
          ),
          IconButton(
            icon: Icon(isSpeaking ? Icons.stop : Icons.volume_up),
            onPressed: isSpeaking ? stopSpeaking : speakPage,
          ),
        ],
      ),
      body: PageView.builder(
        controller: _pageController,
        scrollDirection: Axis.horizontal,
        itemCount: pages.length,
        onPageChanged: (index) {
          stopSpeaking();
          setState(() => currentPage = index);
        },
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Text(
                pages[index].text,
                style: TextStyle(
                  fontSize: fontSize,
                  height: 1.6,
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
