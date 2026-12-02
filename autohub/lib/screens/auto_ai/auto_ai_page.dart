import 'package:flutter/material.dart';

import '../../services/auto_ai_service.dart';

class AutoAIPage extends StatefulWidget {
  const AutoAIPage({
    super.key,
  });

  @override
  State<AutoAIPage> createState() =>
      _AutoAIPageState();
}

class _AutoAIPageState
    extends State<AutoAIPage> {
  final AutoAIService _aiService =
      AutoAIService();

  final TextEditingController _controller =
      TextEditingController();

  final ScrollController _scrollController =
      ScrollController();

  final List<_Message> _messages = [];

  bool _isLoading = false;

  // ============================================================
  // SEND MESSAGE
  // ============================================================

  Future<void> _sendMessage() async {
    final String question =
        _controller.text.trim();

    if (question.isEmpty || _isLoading) {
      return;
    }

    setState(() {
      _messages.add(
        _Message(
          text: question,
          isUser: true,
        ),
      );

      _controller.clear();
      _isLoading = true;
    });

    _scrollToBottom();

    try {
      final String answer =
          await _aiService.sendMessage(
        question,
      );

      if (!mounted) return;

      setState(() {
        _messages.add(
          _Message(
            text: answer,
            isUser: false,
          ),
        );

        _isLoading = false;
      });

      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _messages.add(
          _Message(
            text: e
                .toString()
                .replaceFirst(
                  'Exception: ',
                  '',
                ),
            isUser: false,
            isError: true,
          ),
        );

        _isLoading = false;
      });

      _scrollToBottom();
    }
  }

  // ============================================================
  // QUICK QUESTION
  // ============================================================

  void _useSuggestion(String text) {
    setState(() {
      _controller.text = text;

      _controller.selection =
          TextSelection.fromPosition(
        TextPosition(
          offset: _controller.text.length,
        ),
      );
    });
  }

  // ============================================================
  // SCROLL
  // ============================================================

  void _scrollToBottom() {
    WidgetsBinding.instance
        .addPostFrameCallback(
      (_) {
        if (!_scrollController.hasClients) {
          return;
        }

        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration:
              const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      },
    );
  }

  // ============================================================
  // DISPOSE
  // ============================================================

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  // ============================================================
  // BUILD
  // ============================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor:
          Colors.grey.shade50,

      appBar: AppBar(
        title: const Row(
          children: [
            Icon(
              Icons.auto_awesome,
              color: Colors.blue,
            ),
            SizedBox(width: 8),
            Text(
              'AutoAI',
              style: TextStyle(
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),

      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? _buildWelcome()
                : ListView.builder(
                    controller:
                        _scrollController,
                    padding:
                        const EdgeInsets.all(16),
                    itemCount:
                        _messages.length,
                    itemBuilder:
                        (context, index) {
                      return _buildMessage(
                        _messages[index],
                      );
                    },
                  ),
          ),

          if (_isLoading)
            Padding(
              padding:
                  const EdgeInsets.fromLTRB(
                16,
                0,
                16,
                8,
              ),
              child: Row(
                children: [
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child:
                        CircularProgressIndicator(
                      strokeWidth: 2,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'AutoAI sedang berpikir...',
                    style: TextStyle(
                      color:
                          Colors.grey.shade600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),

          // ======================================================
          // INPUT
          // ======================================================

          SafeArea(
            child: Container(
              padding:
                  const EdgeInsets.fromLTRB(
                12,
                8,
                12,
                10,
              ),
              color: Colors.white,
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller:
                          _controller,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction:
                          TextInputAction.send,
                      onSubmitted: (_) {
                        _sendMessage();
                      },
                      decoration:
                          InputDecoration(
                        hintText:
                            'Tanya AutoAI...',
                        filled: true,
                        fillColor:
                            Colors.grey.shade100,
                        border:
                            OutlineInputBorder(
                          borderRadius:
                              BorderRadius.circular(
                            24,
                          ),
                          borderSide:
                              BorderSide.none,
                        ),
                        contentPadding:
                            const EdgeInsets
                                .symmetric(
                          horizontal: 16,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 8),

                  CircleAvatar(
                    radius: 24,
                    backgroundColor:
                        Colors.blue,
                    child: IconButton(
                      onPressed:
                          _isLoading
                              ? null
                              : _sendMessage,
                      icon: const Icon(
                        Icons.send,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // WELCOME
  // ============================================================

  Widget _buildWelcome() {
    return SingleChildScrollView(
      padding:
          const EdgeInsets.all(20),
      child: Column(
        children: [
          const SizedBox(height: 30),

          Container(
            width: 82,
            height: 82,
            decoration:
                BoxDecoration(
              color:
                  Colors.blue.shade50,
              shape:
                  BoxShape.circle,
            ),
            child: const Icon(
              Icons.auto_awesome,
              color: Colors.blue,
              size: 42,
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'Halo! Saya AutoAI 👋',
            textAlign:
                TextAlign.center,
            style: TextStyle(
              fontSize: 24,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 8),

          Text(
            'Saya siap membantu kamu mencari dan memahami mobil di AutoHub.',
            textAlign:
                TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color:
                  Colors.grey.shade600,
              height: 1.5,
            ),
          ),

          const SizedBox(height: 26),

          _suggestion(
            '🚗',
            'Mobil keluarga apa yang cocok untuk saya?',
          ),

          _suggestion(
            '💰',
            'Berapa kisaran harga Toyota Avanza 2022?',
          ),

          _suggestion(
            '⚖️',
            'Bandingkan Avanza dan Xpander.',
          ),

          _suggestion(
            '🔎',
            'Apa yang harus diperiksa saat membeli mobil bekas?',
          ),
        ],
      ),
    );
  }

  Widget _suggestion(
    String icon,
    String text,
  ) {
    return Container(
      width: double.infinity,
      margin:
          const EdgeInsets.only(
        bottom: 10,
      ),
      child: OutlinedButton(
        onPressed: () {
          _useSuggestion(text);
        },
        style:
            OutlinedButton.styleFrom(
          padding:
              const EdgeInsets.all(15),
          alignment:
              Alignment.centerLeft,
          shape:
              RoundedRectangleBorder(
            borderRadius:
                BorderRadius.circular(14),
          ),
        ),
        child: Text(
          '$icon  $text',
          style:
              const TextStyle(
            fontSize: 13,
          ),
        ),
      ),
    );
  }

  // ============================================================
  // MESSAGE BUBBLE
  // ============================================================

  Widget _buildMessage(
    _Message message,
  ) {
    return Align(
      alignment: message.isUser
          ? Alignment.centerRight
          : Alignment.centerLeft,
      child: Container(
        constraints:
            BoxConstraints(
          maxWidth:
              MediaQuery.of(context)
                      .size
                      .width *
                  0.84,
        ),
        margin:
            const EdgeInsets.only(
          bottom: 10,
        ),
        padding:
            const EdgeInsets.all(
          14,
        ),
        decoration:
            BoxDecoration(
          color: message.isUser
              ? Colors.blue
              : message.isError
                  ? Colors.red.shade50
                  : Colors.white,
          borderRadius:
              BorderRadius.circular(
            16,
          ),
          border:
              Border.all(
            color: message.isUser
                ? Colors.blue
                : message.isError
                    ? Colors.red.shade100
                    : Colors.grey.shade200,
          ),
        ),
        child: SelectableText(
          message.text,
          style: TextStyle(
            fontSize: 14,
            height: 1.5,
            color: message.isUser
                ? Colors.white
                : message.isError
                    ? Colors.red.shade800
                    : Colors.black87,
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// MESSAGE MODEL
// ============================================================================

class _Message {
  final String text;
  final bool isUser;
  final bool isError;

  const _Message({
    required this.text,
    required this.isUser,
    this.isError = false,
  });
}