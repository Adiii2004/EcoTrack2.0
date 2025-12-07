import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:google_generative_ai/google_generative_ai.dart';

// --- Gemini API Key ---
const String _geminiApiKey = 'AIzaSyARYFJW0vlIi4YHsxZ3KOfW9xY2NDCWlTI';

// --- Color Palette ---
const Color kBackgroundColorStart = Color(0xFFE3F3F3);
const Color kBackgroundColorEnd = Color(0xFFD7F0E8);
const Color kBotBubbleColor = Color(0xFFFFFFFF);
const Color kUserBubbleColor = Color(0xFF2DB684);
const Color kQuickReplyColor = Color(0xFFFFFFFF);
const Color kSendButtonColor = Color(0xFF2DB684);
const Color kTextFieldBackgroundColor = Color(0xFFFFFFFF);
const Color kAppBarTextColor = Color(0xFF333333);
const Color kHintTextColor = Color(0xFF888888);
const Color kOnlineStatusColor = Color(0xFF2DB684);

// Chat message model
class ChatMessage {
  final String text;
  final bool isUser;
  final bool isAqiInfo;

  ChatMessage({
    required this.text,
    required this.isUser,
    this.isAqiInfo = false,
  });
}

// --- Chat Screen ---
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _textController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<ChatMessage> _messages = [];
  bool _isLoading = false;

  // --- Gemini state ---
  GenerativeModel? _model;
  ChatSession? _chat;

  @override
  void initState() {
    super.initState();
    _messages.addAll([
      ChatMessage(
        text:
            "Hello! I'm EcoMate, your eco-friendly assistant. I'm here to help you with environmental questions, eco tips, and guide you through EcoTrack AI features! 🧘‍♀️",
        isUser: false,
      ),
      ChatMessage(
        text:
            "What would you like to know about today? You can ask me anything eco-related or use the quick options below!",
        isUser: false,
      ),
    ]);

    _model = GenerativeModel(
      model: 'gemini-2.5-flash',
      apiKey: _geminiApiKey,
      systemInstruction: Content.system("""
        You are EcoMate, an AI assistant that ONLY answers questions related to the environment, sustainability, ecology, pollution, green practices, or eco-friendly topics. 🌍

        If a user asks a question that is not related to the environment, politely refuse and say:
        "Sorry, I can only help with environment-related questions. 🌱"

        Keep responses clear, concise, and user-friendly.
        """),
    );

    _chat = _model!.startChat();
  }

  @override
  void dispose() {
    _textController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  final List<String> _environmentKeywords = [
    "environment",
    "climate",
    "pollution",
    "eco",
    "green",
    "aqi",
    "global warming",
    "sustainability",
    "waste",
    "plastic",
    "recycle",
    "air quality",
    "carbon",
    "nature",
    "forest",
    "biodiversity",
    "tree",
    "garbage",
    "compost",
    "emmisions",
    "conservation",
    "wildlife",
    "energy",
    "water",
    "solar",
    "wind",
    "environmental",
    "ecology",
    "environmentally",
    "eco-friendly",
    "eco friendly",
  ];

  bool _isEnvironmentTopic(String input) {
    return _environmentKeywords.any((kw) => input.toLowerCase().contains(kw));
  }

  void _handleSubmitted(String text) {
    if (text.trim().isEmpty) return;

    _textController.clear();
    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _isLoading = true;
    });
    _scrollToBottom();

    if (!_isEnvironmentTopic(text)) {
      setState(() {
        _isLoading = false;
        _messages.add(
          ChatMessage(
            text:
                "Sorry, I can only help with environment-related questions. 🌱",
            isUser: false,
          ),
        );
      });
      return;
    }

    _getGeminiResponse(text)
        .then((response) {
          setState(() {
            _isLoading = false;
            if (response.toLowerCase().contains("[show_aqi_info]")) {
              _messages.add(
                ChatMessage(text: "AQI Info", isUser: false, isAqiInfo: true),
              );
            } else {
              _messages.add(ChatMessage(text: response, isUser: false));
            }
          });
          _scrollToBottom();
        })
        .catchError((error) {
          setState(() {
            _isLoading = false;
            _messages.add(
              ChatMessage(
                text: "API Error:\n${error.toString()}",
                isUser: false,
              ),
            );
          });
          _scrollToBottom();
        });
  }

  Future<String> _getGeminiResponse(String prompt) async {
    if (_chat == null) {
      throw Exception('Chat session not initialized.');
    }
    try {
      final response = await _chat!.sendMessage(Content.text(prompt));
      final text = response.text;
      if (text == null) {
        throw Exception('No response from API.');
      }
      return text;
    } catch (e) {
      debugPrint('Error sending message to Gemini: $e');
      rethrow;
    }
  }

  void _scrollToBottom() {
    Timer(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [kBackgroundColorStart, kBackgroundColorEnd],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
                itemCount: _messages.length + (_isLoading ? 1 : 0) + 1,
                itemBuilder: (context, index) {
                  if (index < _messages.length) {
                    final message = _messages[index];
                    if (message.isAqiInfo) return _buildAqiInfoMessage();
                    return message.isUser
                        ? _buildUserMessage(message.text)
                        : _buildBotMessage(message.text);
                  }
                  if (_isLoading && index == _messages.length) {
                    return _buildTypingIndicator();
                  }
                  return _buildQuickReplies();
                },
              ),
            ),
            _buildTextInputArea(),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            GestureDetector(
              onTap: () {
                Navigator.of(context).pop();
              },
              child: const Icon(Icons.arrow_back, color: kAppBarTextColor),
            ),
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: const Color(0xFF2DB684),
                  radius: 20,
                  child: Image.asset(
                    'assets/svg/chatboticon.png',
                    height: 24,
                    width: 24,
                  ),
                ),
                const SizedBox(width: 10),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'EcoMate',
                      style: TextStyle(
                        color: kAppBarTextColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                      ),
                    ),
                    Text(
                      'Your Eco Assistant 🤖',
                      style: TextStyle(
                        color: kAppBarTextColor.withOpacity(0.7),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const Icon(Icons.info_outline, color: kAppBarTextColor),
          ],
        ),
      ),
    );
  }

  /// Updated Bot Message with Bold Headers (without asterisks)
  Widget _buildBotMessage(String text) {
    final lines = text.split('\n');
    final processedItems = <Map<String, dynamic>>[];

    for (var line in lines) {
      final trimmed = line.trim();

      // Check if line starts with "* **" pattern (bold header with asterisks)
      if (trimmed.startsWith('* **') || trimmed.startsWith('**')) {
        // Extract the content between ** markers
        final withoutStar =
            trimmed.startsWith('* **')
                ? trimmed.substring(4)
                : trimmed.substring(2);

        // Split by ** to separate header and description
        final parts = withoutStar.split('**');

        if (parts.length >= 2) {
          final header = parts[0].trim();
          final description = parts.sublist(1).join('').trim();

          processedItems.add({'header': header, 'description': description});
        }
      } else if (trimmed.startsWith('*')) {
        // Regular bullet point without bold
        processedItems.add({
          'header': null,
          'description': trimmed.substring(1).trim(),
        });
      }
    }

    // If we found formatted items, display them
    if (processedItems.isNotEmpty) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CircleAvatar(
              backgroundColor: const Color(0xFF2DB684),
              radius: 16,
              child: Image.asset(
                'assets/svg/chatboticon.png',
                height: 18,
                width: 18,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: const BoxDecoration(
                  color: kBotBubbleColor,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(4),
                    topRight: Radius.circular(16),
                    bottomLeft: Radius.circular(16),
                    bottomRight: Radius.circular(16),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(processedItems.length, (index) {
                    final item = processedItems[index];
                    final header = item['header'];
                    final description = item['description'];

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "${index + 1}. ",
                            style: const TextStyle(
                              fontSize: 15,
                              color: kAppBarTextColor,
                            ),
                          ),
                          Expanded(
                            child: RichText(
                              text: TextSpan(
                                style: const TextStyle(
                                  fontSize: 15,
                                  color: kAppBarTextColor,
                                  height: 1.4,
                                ),
                                children: [
                                  if (header != null)
                                    TextSpan(
                                      text: '$header ',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  TextSpan(text: description),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // Default rendering for non-formatted text
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFF2DB684),
            radius: 16,
            child: Image.asset(
              'assets/svg/chatboticon.png',
              height: 18,
              width: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: kBotBubbleColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Text(
                text,
                style: const TextStyle(fontSize: 15, color: kAppBarTextColor),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUserMessage(String text) {
    return Align(
      alignment: Alignment.centerRight,
      child: Container(
        margin: const EdgeInsets.only(top: 8, bottom: 8, left: 60),
        padding: const EdgeInsets.all(14),
        decoration: const BoxDecoration(
          color: kUserBubbleColor,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(16),
            topRight: Radius.circular(4),
            bottomLeft: Radius.circular(16),
            bottomRight: Radius.circular(16),
          ),
        ),
        child: Text(
          text,
          style: const TextStyle(fontSize: 15, color: Colors.white),
        ),
      ),
    );
  }

  Widget _buildAqiInfoMessage() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFF2DB684),
            radius: 16,
            child: Image.asset(
              'assets/svg/chatboticon.png',
              height: 18,
              width: 18,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(
                color: kBotBubbleColor,
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(4),
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'AQI (Air Quality Index) measures air pollution levels from 0-500. 📊',
                    style: TextStyle(fontSize: 15, color: kAppBarTextColor),
                  ),
                  const SizedBox(height: 12),
                  _buildAqiLegendItem(Colors.green, '0-50: Good (Safe)'),
                  const SizedBox(height: 6),
                  _buildAqiLegendItem(Colors.orange, '51-100: Moderate'),
                  const SizedBox(height: 6),
                  _buildAqiLegendItem(Colors.red, '101+: Unhealthy'),
                  const SizedBox(height: 12),
                  const Text(
                    'High AQI can cause respiratory issues, especially in sensitive individuals.',
                    style: TextStyle(fontSize: 15, color: kAppBarTextColor),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAqiLegendItem(Color color, String text) {
    return Row(
      children: [
        CircleAvatar(radius: 5, backgroundColor: color),
        const SizedBox(width: 8),
        Text(
          text,
          style: const TextStyle(fontSize: 14, color: kAppBarTextColor),
        ),
      ],
    );
  }

  Widget _buildQuickReplies() {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        alignment: WrapAlignment.center,
        children: [
          _buildQuickReplyChip('What is AQI?'),
          _buildQuickReplyChip('How to dispose plastic?'),
          _buildQuickReplyChip('Carbon Calculator'),
          _buildQuickReplyChip('Eco Tips'),
        ],
      ),
    );
  }

  Widget _buildQuickReplyChip(String text) {
    return ActionChip(
      label: Text(text),
      onPressed: () => _handleSubmitted(text),
      backgroundColor: kQuickReplyColor,
      labelStyle: const TextStyle(color: kAppBarTextColor, fontSize: 13),
      shape: const StadiumBorder(),
      elevation: 1,
      pressElevation: 3,
    );
  }

  Widget _buildTypingIndicator() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          CircleAvatar(
            backgroundColor: const Color(0xFF2DB684),
            radius: 16,
            child: Image.asset(
              'assets/svg/chatboticon.png',
              height: 18,
              width: 18,
            ),
          ),
          const SizedBox(width: 12),
          const Text(
            "EcoMate is typing...",
            style: TextStyle(
              fontStyle: FontStyle.italic,
              color: kHintTextColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextInputArea() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: const BoxDecoration(
        color: kTextFieldBackgroundColor,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black12,
            blurRadius: 10,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 8, bottom: 8),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 4,
                  backgroundColor: kOnlineStatusColor,
                ),
                const SizedBox(width: 8),
                Text(
                  'EcoMate is online',
                  style: TextStyle(
                    color: kHintTextColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          Row(
            children: [
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 15),
                  child: TextField(
                    controller: _textController,
                    onSubmitted: _handleSubmitted,
                    decoration: InputDecoration(
                      hintText: 'Ask me anything eco-friend...',
                      hintStyle: const TextStyle(color: kHintTextColor),
                      filled: true,
                      fillColor: Colors.grey[100],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(30),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 14,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              const Icon(Icons.mic, color: kHintTextColor, size: 24),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: () => _handleSubmitted(_textController.text),
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: const BoxDecoration(
                    color: kSendButtonColor,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.send, color: Colors.white, size: 20),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
