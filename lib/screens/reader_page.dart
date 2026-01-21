import 'package:flutter/material.dart';
import 'package:flutter_tts/flutter_tts.dart';
import '../models/page_model.dart';
import '../models/bookmark_model.dart';
import '../services/bookmark_service.dart';
import 'bookmark_page.dart';

class ReaderPage extends StatefulWidget {
  const ReaderPage({super.key});

  @override
  State<ReaderPage> createState() => _ReaderPageState();
}

class _ReaderPageState extends State<ReaderPage> {
  final PageController _pageController = PageController();
  final FlutterTts flutterTts = FlutterTts();

  // Book info
  final String bookId = 'book_1';
  final String bookTitle = 'Flutter Learning Guide';

  int currentPage = 0;
  double fontSize = 18;
  bool isSpeaking = false;
  bool isCurrentPageBookmarked = false;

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
    _checkBookmarkStatus();
  }

  Future<void> initTts() async {
    await flutterTts.setEngine("com.google.android.tts");
    await flutterTts.setLanguage("en-US");
    await flutterTts.setSpeechRate(0.5);
    await flutterTts.setPitch(1.0);
    await flutterTts.setVolume(1.0);
  }

  Future<void> _checkBookmarkStatus() async {
    final isBookmarked = await BookmarkService.isBookmarked(
      bookId,
      pages[currentPage].pageNo,
    );
    setState(() => isCurrentPageBookmarked = isBookmarked);
  }

  Future<void> _toggleBookmark() async {
    final bookmark = BookmarkModel(
      bookId: bookId,
      bookTitle: bookTitle,
      pageNo: pages[currentPage].pageNo,
      timestamp: DateTime.now(),
    );

    final isNowBookmarked = await BookmarkService.toggleBookmark(bookmark);
    setState(() => isCurrentPageBookmarked = isNowBookmarked);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isNowBookmarked
              ? 'Page ${pages[currentPage].pageNo} bookmarked'
              : 'Bookmark removed',
        ),
        duration: const Duration(seconds: 1),
      ),
    );
  }

  Future<void> _openBookmarkPage() async {
    final result = await Navigator.push<Map<String, dynamic>>(
      context,
      MaterialPageRoute(builder: (context) => const BookmarkPage()),
    );

    // Navigate to selected page if returned
    if (result != null && result['pageNo'] != null) {
      final pageNo = result['pageNo'] as int;
      final pageIndex = pages.indexWhere((p) => p.pageNo == pageNo);
      if (pageIndex != -1) {
        _pageController.jumpToPage(pageIndex);
        setState(() => currentPage = pageIndex);
        _checkBookmarkStatus();
      }
    }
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
          IconButton(
            icon: Icon(
              isCurrentPageBookmarked ? Icons.bookmark : Icons.bookmark_border,
              color: isCurrentPageBookmarked ? Colors.orange : null,
            ),
            onPressed: _toggleBookmark,
          ),
          IconButton(
            icon: const Icon(Icons.collections_bookmark),
            onPressed: _openBookmarkPage,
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
          _checkBookmarkStatus();
        },
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Text(
                pages[index].text,
                style: TextStyle(fontSize: fontSize, height: 1.6),
              ),
            ),
          );
        },
      ),
    );
  }
}
