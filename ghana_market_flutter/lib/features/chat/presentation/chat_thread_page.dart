import 'package:flutter/material.dart';

class ChatThreadPage extends StatelessWidget {
  const ChatThreadPage({super.key, required this.seller});

  final String seller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(seller),
        actions: [
          IconButton(onPressed: () {}, icon: const Icon(Icons.storefront)),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                _Bubble(text: 'Hi, is this item still available?', mine: true),
                _Bubble(
                  text:
                      'Yes. I can dispatch today after escrow payment is confirmed.',
                  mine: false,
                ),
                _Bubble(
                  text:
                      'Great. Please send the black color and use door delivery.',
                  mine: true,
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
            child: Row(
              children: [
                IconButton.filledTonal(
                  onPressed: () {},
                  icon: const Icon(Icons.add_photo_alternate),
                ),
                const SizedBox(width: 8),
                const Expanded(
                  child: TextField(
                    decoration: InputDecoration(
                      hintText: 'Message seller',
                      border: OutlineInputBorder(),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(
                    onPressed: () {}, icon: const Icon(Icons.send)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.mine});

  final String text;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 280),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: mine ? Theme.of(context).colorScheme.primary : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.black12),
        ),
        child: Text(
          text,
          style: TextStyle(color: mine ? Colors.white : Colors.black87),
        ),
      ),
    );
  }
}
