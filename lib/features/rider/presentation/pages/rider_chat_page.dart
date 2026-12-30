import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../features/auth/presentation/providers/auth_provider.dart';
import '../../../../orders/order_service.dart';
import '../../domain/repositories/rider_repository.dart';
import '../widgets/rider_widgets.dart';

class RiderChatPage extends StatefulWidget {
  const RiderChatPage({
    required this.orderId,
    required this.customerName,
    super.key,
  });

  final String orderId;
  final String customerName;

  @override
  State<RiderChatPage> createState() => _RiderChatPageState();
}

class _RiderChatPageState extends State<RiderChatPage> {
  static const _quickReplies = [
    "I'm outside",
    'On my way',
    'Please share your location',
  ];

  final _controller = TextEditingController();
  final _scrollController = ScrollController();
  bool _sending = false;

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _send([String? text]) async {
    final message = (text ?? _controller.text).trim();
    final userId = context.read<AuthProvider>().currentUser?.id;
    if (message.isEmpty || userId == null || _sending) return;
    setState(() => _sending = true);
    try {
      await OrdersService.I.sendMessage(widget.orderId, userId, message);
      if (!mounted) return;
      if (text == null) _controller.clear();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
    } catch (_) {
      if (mounted) {
        riderMessage(context, 'Message not sent. Check your connection.');
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final userId = context.watch<AuthProvider>().currentUser?.id;
    return Scaffold(
      backgroundColor: RiderColors.background,
      appBar: AppBar(
        backgroundColor: RiderColors.background,
        title: Text(
          '${widget.customerName} (Customer)',
          style: riderText(16, weight: FontWeight.w700),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: StreamBuilder<List<ChatMessage>>(
              stream: OrdersService.I.messages(widget.orderId),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Could not load messages.',
                      style: riderText(13, color: RiderColors.muted),
                    ),
                  );
                }
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: RiderColors.ink),
                  );
                }
                final messages = snapshot.data ?? const <ChatMessage>[];
                if (messages.isEmpty) {
                  return Center(
                    child: Text(
                      'Start a conversation with ${widget.customerName}.',
                      style: riderText(13, color: RiderColors.muted),
                    ),
                  );
                }
                return ListView.builder(
                  controller: _scrollController,
                  padding: const EdgeInsets.all(18),
                  itemCount: messages.length,
                  itemBuilder: (context, index) {
                    final message = messages[index];
                    final isMine = message.senderId == userId;
                    return Align(
                      alignment: isMine
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.72,
                        ),
                        margin: const EdgeInsets.only(bottom: 10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: isMine ? RiderColors.ink : RiderColors.field,
                          border: isMine
                              ? null
                              : Border.all(color: RiderColors.line),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Text(
                          message.text,
                          style: riderText(
                            13,
                            color: isMine ? Colors.white : RiderColors.ink,
                          ),
                        ),
                      ),
                    );
                  },
                );
              },
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              scrollDirection: Axis.horizontal,
              children: [
                for (final reply in _quickReplies)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      label: Text(reply, style: riderText(11)),
                      onPressed: _sending ? null : () => _send(reply),
                    ),
                  ),
              ],
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      textInputAction: TextInputAction.send,
                      onSubmitted: (_) => _send(),
                      decoration: InputDecoration(
                        hintText: 'Type a message',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: RiderColors.line),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(color: RiderColors.line),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    onPressed: _sending ? null : _send,
                    style: IconButton.styleFrom(
                      backgroundColor: RiderColors.ink,
                    ),
                    icon: const Icon(Icons.send_rounded, color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class RiderChatList extends StatelessWidget {
  const RiderChatList({super.key});

  @override
  Widget build(BuildContext context) {
    final riderId = context.watch<AuthProvider>().currentUser?.id;
    if (riderId == null) {
      return const Center(child: Text('Please sign in again.'));
    }
    return StreamBuilder(
      stream: context.read<RiderRepository>().assignedOrders(riderId),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(
            child: Text('Could not load your conversations.'),
          );
        }
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: RiderColors.ink),
          );
        }
        final active = (snapshot.data ?? [])
            .where((order) => !order.isDelivered)
            .toList();
        if (active.isEmpty) {
          return Center(
            child: Text(
              'Your active delivery conversations will appear here.',
              textAlign: TextAlign.center,
              style: riderText(13, color: RiderColors.muted),
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(18),
          itemCount: active.length,
          separatorBuilder: (_, _) => const SizedBox(height: 10),
          itemBuilder: (context, index) {
            final order = active[index];
            return ListTile(
              tileColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: const BorderSide(color: RiderColors.line),
              ),
              leading: const CircleAvatar(
                backgroundColor: RiderColors.softAccent,
                child: Icon(Icons.person_outline, color: RiderColors.ink),
              ),
              title: Text(
                order.customerName,
                style: riderText(13, weight: FontWeight.w700),
              ),
              subtitle: Text(
                'Order #${order.number} · ${order.address}',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: riderText(11, color: RiderColors.muted),
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => RiderChatPage(
                    orderId: order.id,
                    customerName: order.customerName,
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}
