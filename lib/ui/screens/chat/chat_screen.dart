import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../../providers/chat_provider.dart';
import '../../../data/models/chat_message.dart';

class ChatScreen extends StatefulWidget {
  static const routeName = '/chat';
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final _controller = TextEditingController();
  final _scrollController = ScrollController();

  bool _showSend = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      final hasText = _controller.text.trim().isNotEmpty;
      if (hasText != _showSend) setState(() => _showSend = hasText);
    });
  }

  @override
  void dispose() {
    // ضمان حفظ السجل عند الخروج
    // ignore: discarded_futures
    context.read<ChatProvider>().forceSave();

    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scrollController.hasClients) return;
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void _snack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), behavior: SnackBarBehavior.floating),
    );
  }

  Future<void> _showDeleteMenu() async {
    final p = context.read<ChatProvider>();

    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text('إدارة المحادثة'),
                subtitle: Text('اختر ما تريد حذفه'),
              ),
              ListTile(
                leading: const Icon(Icons.backspace_outlined),
                title: const Text('حذف آخر رسالة'),
                onTap: () => Navigator.pop(context, 'last1'),
              ),
              ListTile(
                leading: const Icon(Icons.layers_clear_outlined),
                title: const Text('حذف آخر 10 رسائل'),
                onTap: () => Navigator.pop(context, 'last10'),
              ),
              ListTile(
                leading: const Icon(Icons.delete_forever_outlined),
                title: const Text('مسح المحادثة بالكامل'),
                subtitle: const Text('سيتم حذف كل الرسائل'),
                onTap: () => Navigator.pop(context, 'clearAll'),
              ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );

    if (action == null) return;

    // تأكيد فقط للمسح الكامل
    if (action == 'clearAll') {
      final ok = await showDialog<bool>(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('مسح المحادثة'),
          content: const Text('هل أنت متأكد؟ سيتم حذف كل الرسائل.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('إلغاء'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('حذف'),
            ),
          ],
        ),
      );

      if (ok == true) {
        await p.clear();
        _snack('✅ تم مسح المحادثة');
      }
      return;
    }

    if (action == 'last1') {
      await p.deleteLast(1);
      _snack('🗑️ تم حذف آخر رسالة');
      return;
    }

    if (action == 'last10') {
      await p.deleteLast(10);
      _snack('🗑️ تم حذف آخر 10 رسائل');
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.watch<ChatProvider>();

    if (p.loadingHistory) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    _scrollToBottom();

    return Scaffold(
      appBar: AppBar(
        title: const Text('المساعد الذكي'),
        actions: [
          IconButton(
            tooltip: 'إدارة الحذف',
            onPressed: _showDeleteMenu,
            icon: const Icon(Icons.more_vert),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(12),
              itemCount: p.messages.length + (p.isTyping ? 1 : 0),
              itemBuilder: (_, i) {
                if (p.isTyping && i == p.messages.length) {
                  return const Align(
                    alignment: Alignment.centerLeft,
                    child: _TypingBubble(),
                  );
                }

                final m = p.messages[i];
                final isUser = m.sender == MessageSender.user;

                return _MessageBubble(
                  text: m.text,
                  isUser: isUser,
                  onLongPress: () => _onMessageLongPress(index: i, text: m.text),
                );
              },
            ),
          ),
          const Divider(height: 1),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      minLines: 1,
                      maxLines: 4,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(context),
                      decoration: const InputDecoration(
                        hintText: 'اكتب رسالتك...',
                        border: OutlineInputBorder(),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  if (_showSend)
                    IconButton(
                      iconSize: 28,
                      onPressed: p.isTyping ? null : () => _send(context),
                      icon: const Icon(Icons.send),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _onMessageLongPress({
    required int index,
    required String text,
  }) async {
    final p = context.read<ChatProvider>();

    final action = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const ListTile(
                title: Text('خيارات الرسالة'),
              ),
              ListTile(
                leading: const Icon(Icons.copy),
                title: const Text('نسخ'),
                onTap: () => Navigator.pop(context, 'copy'),
              ),
              if (index != 0) // لا تحذف رسالة الترحيب
                ListTile(
                  leading: const Icon(Icons.delete_outline),
                  title: const Text('حذف هذه الرسالة فقط'),
                  onTap: () => Navigator.pop(context, 'deleteOne'),
                ),
              const SizedBox(height: 10),
            ],
          ),
        );
      },
    );

    if (action == null) return;

    if (action == 'copy') {
      await Clipboard.setData(ClipboardData(text: text));
      _snack('✅ تم النسخ');
      return;
    }

    if (action == 'deleteOne') {
      await p.deleteMessageAt(index);
      _snack('🗑️ تم حذف الرسالة');
      return;
    }
  }

  Future<void> _send(BuildContext context) async {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    _controller.clear();
    await context.read<ChatProvider>().send(text);
  }
}

class _TypingBubble extends StatelessWidget {
  const _TypingBubble();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 4),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey.shade300,
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Text('يكتب الآن...'),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final String text;
  final bool isUser;
  final VoidCallback onLongPress;

  const _MessageBubble({
    required this.text,
    required this.isUser,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: GestureDetector(
        onLongPress: onLongPress,
        child: Container(
          margin: const EdgeInsets.symmetric(vertical: 4),
          padding: const EdgeInsets.all(12),
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          decoration: BoxDecoration(
            color: isUser ? Colors.blueAccent : Colors.grey.shade300,
            borderRadius: BorderRadius.circular(14),
          ),
          child: Text(
            text,
            style: TextStyle(
              color: isUser ? Colors.white : Colors.black,
              height: 1.3,
            ),
          ),
        ),
      ),
    );
  }
}
