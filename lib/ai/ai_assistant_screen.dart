import 'dart:async';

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
  bool _onlineReady = false;
  bool _availabilityChecked = false;
  Timer? _availabilityTimer;

  @override
  void initState() {
    super.initState();
    _messages.add(_ChatMessage(
      text: 'سلام! دستیار پکیج‌یار آماده پاسخ‌گویی است. برند، مدل و نشانه خرابی یا کد خطا را بنویس تا پاسخ دقیق همان دستگاه را دریافت کنی.',
      isUser: false,
    ));
    _refreshAvailability();
    _availabilityTimer = Timer.periodic(const Duration(seconds: 20), (_) => _refreshAvailability());
  }

  @override
  void dispose() {
    _availabilityTimer?.cancel();
    _controller.dispose();
    _scrollController.dispose();
    _service.dispose();
    super.dispose();
  }


  String _compactContext(String source, {int maxLength = 1100}) {
    final lines = source
        .split(RegExp(r'\r?\n'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .take(10)
        .toList();
    final compact = lines.join('\n');
    if (compact.length <= maxLength) return compact;
    return '${compact.substring(0, maxLength).trimRight()}…';
  }


  Future<void> _refreshAvailability() async {
    final ready = _service.isConfigured && await _service.isOnlineReady();
    if (!mounted) return;
    if (!_availabilityChecked) {
      setState(() {
        _onlineReady = ready;
        _availabilityChecked = true;
        _messages.add(_ChatMessage(
          text: ready
              ? 'اتصال برقرار شد؛ دستیار آنلاین آماده پاسخ‌گویی است.'
              : 'دستیار در حالت آفلاین آماده پاسخ‌گویی است و از اطلاعات محلی استفاده می‌کند.',
          isUser: false,
        ));
      });
      return;
    }
    if (ready == _onlineReady) return;
    setState(() {
      _onlineReady = ready;
      _messages.add(_ChatMessage(
        text: ready
            ? 'اتصال برقرار شد؛ دستیار آنلاین آماده پاسخ‌گویی است.'
            : 'ارتباط با سرور برقرار نیست؛ دستیار در حالت آفلاین آماده پاسخ‌گویی است.',
        isUser: false,
      ));
    });
    _scrollToBottom();
  }

  List<TextSpan> _formattedSpans(String text, TextStyle base) {
    final spans = <TextSpan>[];
    final lines = text.split('\n');
    for (var lineIndex = 0; lineIndex < lines.length; lineIndex++) {
      final line = lines[lineIndex];
      if (line.startsWith('### ')) {
        spans.add(TextSpan(
          text: line.substring(4) + (lineIndex == lines.length - 1 ? '' : '\n'),
          style: base.copyWith(fontWeight: FontWeight.w900, fontSize: base.fontSize! + 1),
        ));
        continue;
      }
      final parts = RegExp(r'\*\*(.+?)\*\*').allMatches(line);
      var cursor = 0;
      for (final part in parts) {
        if (part.start > cursor) spans.add(TextSpan(text: line.substring(cursor, part.start)));
        spans.add(TextSpan(
          text: part.group(1),
          style: base.copyWith(fontWeight: FontWeight.w800, color: Theme.of(context).colorScheme.primary),
        ));
        cursor = part.end;
      }
      if (cursor < line.length) spans.add(TextSpan(text: line.substring(cursor)));
      if (lineIndex != lines.length - 1) spans.add(const TextSpan(text: '\n'));
    }
    return spans;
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
      final offlineContext = _compactContext(contextText);

      // Until the project owner provisions the backend, this is a local
      // database lookup, not a generative AI answer.
      if (!_service.isConfigured) {
        final offlineReply = offlineContext.trim().isNotEmpty
            ? '### نتیجه جست‌وجو در بانک آفلاین\n$offlineContext\n\nاین اطلاعات از رکوردهای محلی استخراج شده‌اند و هنوز پاسخ تولیدیِ هوش مصنوعی نیستند. موارد «نیازمند بررسی» تأییدیه رسمی سازنده نیستند.'
            : 'برای این سؤال در بانک آفلاین، رکورد مرتبط و قابل اتکایی پیدا نکردم. برند، مدل و کد خطا یا نشانه خرابی را دقیق‌تر بنویس.';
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
        knowledgeContext: _compactContext(contextText, maxLength: 2200),
        history: history,
      );
      if (!mounted) return;
      setState(() => _messages.add(_ChatMessage(text: answer, isUser: false)));
    } catch (error) {
      if (!mounted) return;
      // Keep the local repair database useful when the network is unavailable.
      final offlineContext = _compactContext(contextText);
      final offlineReply = offlineContext.trim().isNotEmpty
          ? '### نتیجه جست‌وجو در بانک آفلاین\n$offlineContext\n\nاین نتیجه از بانک محلی است؛ سرور هوش مصنوعی در دسترس نیست.'
          : 'اتصال آنلاین برقرار نشد و رکورد مرتبطی در بانک آفلاین پیدا نکردم. لطفاً برند، مدل و کد خطا یا علائم خرابی را دقیق‌تر بنویس.';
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
              Text('پاسخ متناسب با برند و مدل • حالت آنلاین و آفلاین', style: TextStyle(fontSize: 10, color: Colors.grey)),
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
            Container(
              width: double.infinity,
              margin: const EdgeInsets.fromLTRB(12, 8, 12, 0),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              decoration: BoxDecoration(
                color: (_onlineReady ? Colors.green : colors.primary).withValues(alpha: .10),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: (_onlineReady ? Colors.green : colors.primary).withValues(alpha: .25)),
              ),
              child: Row(children: [
                Icon(_onlineReady ? Icons.cloud_done_rounded : Icons.offline_bolt_rounded, size: 17, color: _onlineReady ? Colors.green : colors.primary),
                const SizedBox(width: 8),
                Expanded(child: Text(
                  _onlineReady ? 'دستیار آنلاین آماده پاسخ‌گویی است' : 'دستیار آماده است • پاسخ‌گویی از بانک آفلاین',
                  style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
                )),
              ]),
            ),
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
                      child: SelectableText.rich(
                        TextSpan(
                          style: TextStyle(fontSize: 13, height: 1.85, color: message.isError ? Colors.redAccent : colors.onSurface),
                          children: _formattedSpans(message.text, TextStyle(fontSize: 13, height: 1.85, color: message.isError ? Colors.redAccent : colors.onSurface)),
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
