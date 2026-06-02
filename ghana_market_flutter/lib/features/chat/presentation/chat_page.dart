import 'package:flutter/material.dart';

import 'chat_thread_page.dart';

class ChatPage extends StatelessWidget {
  const ChatPage({super.key});

  @override
  Widget build(BuildContext context) {
    final chats = [
      ('Akosua Styles', 'Can you deliver to East Legon today?', '2m'),
      ('Circle Gadgets', 'Warranty card has been added to your order.', '18m'),
      ('Tamale Naturals', 'Your shea set is packed and ready.', '1h'),
    ];

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Chats', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 12),
        ...chats.map(
          (chat) => Card(
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              leading: CircleAvatar(child: Text(chat.$1.substring(0, 1))),
              title: Text(chat.$1),
              subtitle: Text(chat.$2),
              trailing: Text(chat.$3),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ChatThreadPage(seller: chat.$1),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
