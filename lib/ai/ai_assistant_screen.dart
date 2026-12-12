import 'package:flutter/material.dart';

import 'ai_assistant_service.dart';

class AiAssistantScreen extends StatefulWidget {
  const AiAssistantScreen({super.key, required this.knowledgeLoader});

  final Future<String> Function(String question) knowledgeLoader;

  @override
  State<AiAssistantScreen> createState() => _AiAssistantScreenState();
}

class _AiAssistantScreenState extends State<AiAssistantScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  final _service = AiAssistantService();
  final List<_ChatMessage> _messages = [];
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _messages.add(_ChatMessage(
      text: 'سلام! من دستیار هوشمند پکیج‌یار هستم. برند، مدل و نشانه‌های خرابی دستگاه را بنویس تا بر اساس اطلاعات فنی موجود راهنمایی‌ات کنم.',
      isUser: false,
    ));
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    _service.dispose();
    super.dispose();
  }


  String _compactContext(String source) {
    final lines = source
        .split(RegExp(r'\\r?\\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .take(8)
        .toList();
    final compact = lines.join('\\n');
    if (compact.length <= 900) return compact;
    return '${compact.substring(0, 900).trimRight()}…';
  }

  Future<void> _send() async {
    final question = _controller.text.trim();
    if (question.isEmpty || _sending) return;
    _controller.clear();
    setState(() {
      _messages.add(_ChatMessage(text: question, isUser: true));
      _sending = true;
    });
    _scrollToBottom();

    var contextText = '';
    try {
      final normalized = question
          .replaceAll(RegExp(r'[!؟?.,،؛]+'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim()
          .toLowerCase();
      const greetings = {'سلام', 'درود', 'سلام وقت بخیر', 'سلام علیکم', 'علیک سلام', 'خوبی', 'چه خبر', 'hi', 'hello', 'hey'};
      if (greetings.contains(normalized) || normalized.startsWith('سلام ') || normalized.startsWith('درود ')) {
        if (!mounted) return;
        setState(() => _messages.add(_ChatMessage(
          text: 'سلام! آماده‌ام. مشکل پکیج یا کد خطا را بگو؛ اگر ممکن است برند و مدل را هم بنویس.',
          isUser: false,
        )));
        return;
      }
      contextText = await widget.knowledgeLoader(question);

      // Until the project owner provisions the backend, keep this assistant
      // fully local: no network attempt, account, or paid ChatGPT plan needed.
      if (!_service.isConfigured) {
        final offlineReply = contextText.trim().isNotEmpty
            ? 'پاسخ آفلاین از اطلاعات موجود پکیج‌یار:\\n$contextText\\n\\nتوجه: اطلاعاتی که وضعیت «نیازمند بررسی» دارند، تأییدیه سازنده نیستند.'
            : 'برای این سؤال در بانک آفلاین پاسخ مرتبطی پیدا نکردم. برند، مدل و نشانه خرابی یا کد خطا را دقیق‌تر بنویس.';
        if (!mounted) return;
        setState(() => _messages.add(_ChatMessage(text: offlineReply, isUser: false)));
        return;
      }

      final history = _messages
          .where((message) => !message.isUser || message.text != question)
          .where((message) => message.text.isNotEmpty)
          .toList()
          .reversed
          .take(12)
          .toList()
          .reversed
          .map((message) => {
                'role': message.isUser ? 'user' : 'assistant',
                'content': message.text,
              })
          .toList();
      final answer = await _service.ask(
        question: question,
        knowledgeContext: contextText,
        history: history,
      );
      if (!mounted) return;
      setState(() => _messages.add(_ChatMessage(text: answer, isUser: false)));
    } catch (error) {
      if (!mounted) return;
      // Keep the local repair database useful when the network is unavailable.
      final offlineReply = contextText.trim().isNotEmpty
          ? 'اتصال آنلاین برقرار نشد؛ این اطلاعات از بانک آفلاین پیدا شد:\\n$contextText'
          : 'اتصال آنلاین برقرار نشد و پاسخ مرتبطی در بانک آفلاین پیدا نکردم. لطفاً برند، مدل و کد خطا یا علائم خرابی را بنویس.';
      setState(() => _messages.add(_ChatMessage(
        text: offlineReply,
        isUser: false,
        isError: false,
      )));
    } finally {
      if (mounted) {
        setState(() => _sending = false);
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        appBar: AppBar(
          title: const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('متخصص هوشمند پکیج‌یار', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
              Text('فعلاً رایگان؛ پاسخ‌گویی از بانک آفلاین، بدون نیاز به اشتراک ChatGPT', style: TextStyle(fontSize: 10, color: Colors.grey)),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 14),
              child: Icon(Icons.auto_awesome_rounded, color: colors.primary),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: ListView.builder(
                controller: _scrollController,
                padding: const EdgeInsets.fromLTRB(14, 12, 14, 18),
                itemCount: _messages.length + (_sending ? 1 : 0),
                itemBuilder: (context, index) {
                  if (_sending && index == _messages.length) {
                    return const Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: Padding(
                        padding: EdgeInsets.all(12),
                        child: Row(mainAxisSize: MainAxisSize.min, children: [
                          SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                          SizedBox(width: 9),
                          Text('در حال بررسی اطلاعات فنی…', style: TextStyle(fontSize: 11, color: Colors.grey)),
                        ]),
                      ),
                    );
                  }
                  final message = _messages[index];
                  final bubbleColor = message.isUser
                      ? colors.primary.withValues(alpha: .16)
                      : Theme.of(context).cardColor;
                  return Align(
                    alignment: message.isUser
                        ? AlignmentDirectional.centerEnd
                        : AlignmentDirectional.centerStart,
                    child: Container(
                      constraints: BoxConstraints(
                        maxWidth: MediaQuery.sizeOf(context).width * .86,
                      ),
                      margin: const EdgeInsets.only(bottom: 10),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
                      decoration: BoxDecoration(
                        color: bubbleColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: message.isError
                              ? Colors.redAccent.withValues(alpha: .45)
                              : colors.outlineVariant.withValues(alpha: .45),
                        ),
                      ),
                      child: SelectableText(
                        message.text,
                        style: TextStyle(
                          fontSize: 13,
                          height: 1.85,
                          color: message.isError ? Colors.redAccent : null,
                        ),
                      ),
                    ),
                  );
                },
              ),
            ),
            SafeArea(
              top: false,
              child: Container(
                padding: const EdgeInsets.fromLTRB(12, 9, 12, 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  border: Border(top: BorderSide(color: colors.outlineVariant.withValues(alpha: .45))),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _controller,
                        minLines: 1,
                        maxLines: 5,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        decoration: const InputDecoration(
                          hintText: 'مثلاً پکیج بوتان خطای E01 می‌دهد…',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton.filled(
                      onPressed: _sending ? null : _send,
                      icon: const Icon(Icons.send_rounded),
                      color: colors.onPrimary,
                      style: IconButton.styleFrom(backgroundColor: colors.primary),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChatMessage {
  const _ChatMessage({
    required this.text,
    required this.isUser,
    this.isError = false,
  });

  final String text;
  final bool isUser;
  final bool isError;
}
