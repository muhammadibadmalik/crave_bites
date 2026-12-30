import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../features/auth/presentation/providers/auth_provider.dart';
import '../order_service.dart';
import '../theme.dart';
import '../widgets.dart';

/// Private rider chat. Messages live in orders/{orderId}/messages and are
/// shown live with a StreamBuilder, so no phone number is ever shared.
class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key, required this.orderId, required this.title});
  final String orderId;
  final String title;
  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final TextEditingController _ctrl = TextEditingController();
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _ctrl.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _send([String? _]) {
    final t = _ctrl.text.trim();
    final uid = context.read<AuthProvider>().currentUser?.id;
    if (t.isEmpty || uid == null) return;
    _ctrl.clear();
    OrdersService.I.sendMessage(widget.orderId, uid, t).catchError((_) {
      if (mounted) toast(context, 'Message not sent. Check your internet.');
    });
  }

  @override
  Widget build(BuildContext context) {
    final uid = context.watch<AuthProvider>().currentUser?.id;
    return Scaffold(
      backgroundColor: C.bg,
      body: SafeArea(
        child: Column(children: [
          TopBar(widget.title, onBack: () => Navigator.maybePop(context)),
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: OrdersService.I.messages(widget.orderId),
              builder: (context, snap) {
                if (snap.hasError) {
                  return Center(
                      child: Text('Could not load messages.',
                          style: ts(13, color: C.muted)));
                }
                final msgs = snap.data ?? const <ChatMessage>[];
                if (msgs.isEmpty) {
                  return Center(
                      child: Text('Say hello to your rider',
                          style: ts(13, color: C.muted)));
                }
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (_scroll.hasClients) {
                    _scroll.jumpTo(_scroll.position.maxScrollExtent);
                  }
                });
                return LayoutBuilder(builder: (context, box) {
                  return ListView.separated(
                    controller: _scroll,
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
                    itemCount: msgs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 10),
                    itemBuilder: (_, i) {
                      final m = msgs[i];
                      final me = m.senderId == uid;
                      return Align(
                        alignment:
                            me ? Alignment.centerRight : Alignment.centerLeft,
                        child: ConstrainedBox(
                          constraints:
                              BoxConstraints(maxWidth: box.maxWidth * 0.76),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 14, vertical: 10),
                            decoration: BoxDecoration(
                              color: me ? C.ink : C.field,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(16),
                                topRight: const Radius.circular(16),
                                bottomLeft: Radius.circular(me ? 16 : 4),
                                bottomRight: Radius.circular(me ? 4 : 16),
                              ),
                            ),
                            child: Text(m.text,
                                style: ts(13,
                                    height: 1.5,
                                    color: me ? Colors.white : C.ink)),
                          ),
                        ),
                      );
                    },
                  );
                });
              },
            ),
          ),
          Container(
            decoration: const BoxDecoration(
                color: C.bg, border: Border(top: BorderSide(color: C.line))),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Row(children: [
              Expanded(
                child: AppField(
                  controller: _ctrl,
                  hint: 'Type a message',
                  onSubmitted: _send,
                ),
              ),
              const SizedBox(width: 10),
              Material(
                color: C.ink,
                borderRadius: BorderRadius.circular(16),
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: _send,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                    child: Text('Send',
                        style: ts(14, w: FontWeight.w700, color: Colors.white)),
                  ),
                ),
              ),
            ]),
          ),
        ]),
      ),
    );
  }
}
