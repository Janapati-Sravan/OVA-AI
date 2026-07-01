import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/chat_message.dart';
import '../services/auth_provider.dart';
import '../services/storage_service.dart';
import '../utils/helpers.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  List<ChatMessage> messages = [];
  bool isTyping = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = context.read<AuthProvider>().user;
    if (user != null) {
      messages = StorageService.instance.getChatHistory(user.id);
      if (messages.isEmpty) {
        messages = [
          ChatMessage(
            id: generateId(),
            role: 'assistant',
            content: 'Hi, I am OvaBot. Ask me about PCOD or PCOS.',
            timestamp: DateTime.now().toIso8601String(),
          )
        ];
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || isTyping) return;

    final user = context.read<AuthProvider>().user;
    if (user == null) return;

    final userMsg = ChatMessage(
      id: generateId(),
      role: 'user',
      content: text,
      timestamp: DateTime.now().toIso8601String(),
    );

    setState(() {
      messages = [...messages, userMsg];
      _controller.clear();
      isTyping = true;
    });

    await Future.delayed(const Duration(milliseconds: 700));
    final reply = getFallbackAnswer(text);
    final botMsg = ChatMessage(
      id: generateId(),
      role: 'assistant',
      content: reply,
      timestamp: DateTime.now().toIso8601String(),
    );

    setState(() {
      messages = [...messages, botMsg];
      isTyping = false;
    });

    StorageService.instance.saveChatHistory(user.id, messages);
    _scrollToBottom();
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 200), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent + 80,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Expanded(
          child: ListView.builder(
            controller: _scrollController,
            padding: const EdgeInsets.all(16),
            itemCount: messages.length + (isTyping ? 1 : 0),
            itemBuilder: (context, index) {
              if (isTyping && index == messages.length) {
                return const Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.all(8),
                    child: Text('OvaBot is typing...'),
                  ),
                );
              }
              final msg = messages[index];
              final isUser = msg.role == 'user';
              return Align(
                alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(12),
                  constraints: const BoxConstraints(maxWidth: 280),
                  decoration: BoxDecoration(
                    color: isUser ? Colors.purple : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Text(
                    msg.content,
                    style: TextStyle(color: isUser ? Colors.white : Colors.black87, fontSize: 12),
                  ),
                ),
              );
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  decoration: const InputDecoration(hintText: 'Ask about PCOD or PCOS'),
                  onSubmitted: (_) => _send(),
                ),
              ),
              const SizedBox(width: 8),
              IconButton(onPressed: _send, icon: const Icon(Icons.send)),
            ],
          ),
        ),
      ],
    );
  }
}

String getFallbackAnswer(String question) {
  final q = question.toLowerCase();
  if (q.contains('difference')) {
    return 'PCOD is a milder ovarian condition, while PCOS is a broader hormonal and metabolic syndrome.';
  }
  if (q.contains('diet')) {
    return 'Focus on low-GI foods, lean proteins, and healthy fats. Reduce sugar and refined carbs.';
  }
  if (q.contains('insulin')) {
    return 'Insulin resistance is common in PCOS and can raise androgen levels. Lifestyle changes help.';
  }
  if (q.contains('fertility') || q.contains('pregnant')) {
    return 'Many women with PCOD or PCOS can conceive with medical guidance and lifestyle changes.';
  }
  if (q.contains('symptom')) {
   return 'Common PCOS symptoms include irregular periods, acne, excess hair growth, and weight changes. Some people also notice fatigue or mood changes. Symptoms vary from person to person. This is general information only, so please consult a qualified healthcare professional for advice.';
  }
  if (q.contains('diet') || q.contains('food') || q.contains('lifestyle')) {
  return 'Many people find that balanced meals, steady blood sugar, and regular movement help with PCOS. Focus on whole foods, fiber, lean protein, and healthy fats. Small, consistent habits tend to work best. This is general guidance only and not a medical plan.';
  }
  if (q.contains('diagnose') || q.contains('test')) {
  return 'PCOS diagnosis usually involves medical history, symptom review, lab tests, and an ultrasound. A clinician also checks for other causes of similar symptoms. If you are concerned, schedule a visit with a healthcare professional. I can share general information but not diagnose.';
  }
  if (q.contains('fertility')) {
  return 'PCOS can affect ovulation, which may impact fertility, but many people do conceive with the right support. Lifestyle changes and medical guidance can help. A specialist can suggest options based on your situation. This is general information only.';
  }
  if (q.contains('pcod') || q.contains('pcos')) {
  return 'PCOS and PCOD are often used to describe similar hormonal and metabolic patterns. The exact terminology can vary by region and clinician. If you are unsure, ask your doctor which term they use and why. I can share general information but not medical advice.';
  }

  return 'I can help with general questions about PCOS, PCOD, symptoms, and lifestyle support. If you share what you are worried about, I can provide general guidance. Please remember this is informational only and not a medical diagnosis.';
  
}
