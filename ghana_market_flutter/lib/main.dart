import 'package:flutter/material.dart';

void main() {
  runApp(const GhanaMarketApp());
}

class GhanaMarketApp extends StatelessWidget {
  const GhanaMarketApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Makola Live',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0F8A5F),
          primary: const Color(0xFF0F8A5F),
          secondary: const Color(0xFFF2B705),
          surface: const Color(0xFFF8FAF7),
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF8FAF7),
        textTheme: const TextTheme(
          headlineSmall: TextStyle(fontWeight: FontWeight.w800),
          titleLarge: TextStyle(fontWeight: FontWeight.w800),
          titleMedium: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      home: const MarketplaceShell(),
    );
  }
}

class Product {
  const Product({
    required this.name,
    required this.seller,
    required this.location,
    required this.price,
    required this.groupPrice,
    required this.views,
    required this.likes,
    required this.category,
    required this.description,
    required this.colors,
  });

  final String name;
  final String seller;
  final String location;
  final int price;
  final int groupPrice;
  final String views;
  final String likes;
  final String category;
  final String description;
  final List<Color> colors;
}

const products = [
  Product(
    name: 'Kente Streetwear Jacket',
    seller: 'Akosua Styles',
    location: 'Adum, Kumasi',
    price: 420,
    groupPrice: 355,
    views: '28.4k',
    likes: '6.1k',
    category: 'Fashion',
    description: 'Hand-finished kente panels, lined pockets, and same-week dispatch.',
    colors: [Color(0xFF151515), Color(0xFFF2B705), Color(0xFFDA1E28)],
  ),
  Product(
    name: 'Shea Butter Body Set',
    seller: 'Tamale Naturals',
    location: 'Tamale',
    price: 118,
    groupPrice: 94,
    views: '14.9k',
    likes: '3.8k',
    category: 'Beauty',
    description: 'Raw shea, black soap, and baobab oil packed for gifting.',
    colors: [Color(0xFF8E5A2A), Color(0xFFFFD166), Color(0xFFFAF3DD)],
  ),
  Product(
    name: 'Solar Power Bank 30k',
    seller: 'Circle Gadgets',
    location: 'Circle, Accra',
    price: 310,
    groupPrice: 275,
    views: '42.7k',
    likes: '9.3k',
    category: 'Electronics',
    description: 'Fast-charge ports, torch, solar trickle charging, and warranty.',
    colors: [Color(0xFF101820), Color(0xFF0F8A5F), Color(0xFFF8FAF7)],
  ),
];

class MarketplaceShell extends StatefulWidget {
  const MarketplaceShell({super.key});

  @override
  State<MarketplaceShell> createState() => _MarketplaceShellState();
}

class _MarketplaceShellState extends State<MarketplaceShell> {
  int selectedIndex = 0;

  @override
  Widget build(BuildContext context) {
    final pages = [
      ProductVideoFeed(title: 'For You', products: products),
      ProductVideoFeed(title: 'Following', products: products.reversed.toList(), following: true),
      const ChatPage(),
      const ProfilePage(),
    ];

    return Scaffold(
      body: SafeArea(child: pages[selectedIndex]),
      bottomNavigationBar: NavigationBar(
        selectedIndex: selectedIndex,
        onDestinationSelected: (value) => setState(() => selectedIndex = value),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.play_circle_outline), selectedIcon: Icon(Icons.play_circle), label: 'For You'),
          NavigationDestination(icon: Icon(Icons.people_outline), selectedIcon: Icon(Icons.people), label: 'Following'),
          NavigationDestination(icon: Icon(Icons.chat_bubble_outline), selectedIcon: Icon(Icons.chat_bubble), label: 'Chat'),
          NavigationDestination(icon: Icon(Icons.person_outline), selectedIcon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }
}

class ProductVideoFeed extends StatelessWidget {
  const ProductVideoFeed({
    super.key,
    required this.title,
    required this.products,
    this.following = false,
  });

  final String title;
  final List<Product> products;
  final bool following;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: [
              Text(title, style: Theme.of(context).textTheme.headlineSmall),
              const Spacer(),
              IconButton.filledTonal(
                onPressed: () {},
                icon: const Icon(Icons.search),
                tooltip: 'Search products',
              ),
              const SizedBox(width: 8),
              IconButton.filledTonal(
                onPressed: () {},
                icon: const Icon(Icons.shopping_bag_outlined),
                tooltip: 'Orders',
              ),
            ],
          ),
        ),
        Expanded(
          child: PageView.builder(
            scrollDirection: Axis.vertical,
            itemCount: products.length,
            itemBuilder: (context, index) {
              return ProductVideoCard(product: products[index], following: following);
            },
          ),
        ),
      ],
    );
  }
}

class ProductVideoCard extends StatelessWidget {
  const ProductVideoCard({super.key, required this.product, required this.following});

  final Product product;
  final bool following;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Stack(
          fit: StackFit.expand,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: product.colors,
                ),
              ),
              child: Center(
                child: Icon(
                  _categoryIcon(product.category),
                  color: Colors.white.withOpacity(.88),
                  size: 118,
                ),
              ),
            ),
            Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.black.withOpacity(.10), Colors.black.withOpacity(.70)],
                ),
              ),
            ),
            Positioned(
              top: 18,
              left: 18,
              child: Chip(
                avatar: Icon(following ? Icons.verified : Icons.local_fire_department, size: 18),
                label: Text(following ? 'Following seller' : 'Trending in Ghana'),
              ),
            ),
            Positioned(
              right: 12,
              bottom: 116,
              child: Column(
                children: [
                  _ActionButton(icon: Icons.favorite, label: product.likes),
                  _ActionButton(icon: Icons.comment, label: 'Chat'),
                  _ActionButton(icon: Icons.group_add, label: 'Group'),
                  _ActionButton(icon: Icons.share, label: 'Share'),
                ],
              ),
            ),
            Positioned(
              left: 18,
              right: 86,
              bottom: 18,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.name,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(color: Colors.white),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${product.seller} • ${product.location} • ${product.views} views',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 8),
                  Text(product.description, style: const TextStyle(color: Colors.white)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Text(
                        'GH₵${product.groupPrice}',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(color: Colors.white),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'Group buy',
                        style: TextStyle(color: Colors.white.withOpacity(.84)),
                      ),
                      const Spacer(),
                      FilledButton.icon(
                        onPressed: () => showModalBottomSheet<void>(
                          context: context,
                          isScrollControlled: true,
                          builder: (_) => CheckoutSheet(product: product),
                        ),
                        icon: const Icon(Icons.lock),
                        label: const Text('Buy'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    return switch (category) {
      'Fashion' => Icons.checkroom,
      'Beauty' => Icons.spa,
      'Electronics' => Icons.devices,
      _ => Icons.storefront,
    };
  }
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        children: [
          CircleAvatar(
            backgroundColor: Colors.white.withOpacity(.22),
            foregroundColor: Colors.white,
            child: Icon(icon),
          ),
          const SizedBox(height: 4),
          Text(label, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
        ],
      ),
    );
  }
}

class CheckoutSheet extends StatefulWidget {
  const CheckoutSheet({super.key, required this.product});

  final Product product;

  @override
  State<CheckoutSheet> createState() => _CheckoutSheetState();
}

class _CheckoutSheetState extends State<CheckoutSheet> {
  int step = 0;

  @override
  Widget build(BuildContext context) {
    final steps = ['Funds held', 'Seller ships', 'Buyer confirms', 'Seller paid'];

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 18, 20, MediaQuery.of(context).viewInsets.bottom + 24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('Escrow checkout', style: Theme.of(context).textTheme.titleLarge),
              const Spacer(),
              IconButton(onPressed: () => Navigator.pop(context), icon: const Icon(Icons.close)),
            ],
          ),
          const SizedBox(height: 10),
          Text(widget.product.name, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 6),
          Text('Pay GH₵${widget.product.groupPrice} now. The seller receives funds only after delivery confirmation.'),
          const SizedBox(height: 18),
          ...List.generate(steps.length, (index) {
            final active = index <= step;
            return ListTile(
              contentPadding: EdgeInsets.zero,
              leading: CircleAvatar(
                backgroundColor: active ? Theme.of(context).colorScheme.primary : Colors.black12,
                foregroundColor: active ? Colors.white : Colors.black54,
                child: Icon(active ? Icons.check : Icons.lock_outline),
              ),
              title: Text(steps[index]),
              subtitle: Text(_stepCaption(index)),
            );
          }),
          const SizedBox(height: 10),
          FilledButton.icon(
            onPressed: () {
              if (step < steps.length - 1) {
                setState(() => step++);
              }
            },
            icon: const Icon(Icons.account_balance_wallet),
            label: Text(step == 0 ? 'Pay with mobile money' : 'Advance demo status'),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: () {},
            icon: const Icon(Icons.support_agent),
            label: const Text('Open dispute center'),
          ),
        ],
      ),
    );
  }

  String _stepCaption(int index) {
    return switch (index) {
      0 => 'Escrow protects both buyer and seller.',
      1 => 'Tracking is shared in chat when dispatch begins.',
      2 => 'Buyer can approve, request help, or raise a dispute.',
      _ => 'Funds are released after confirmation.',
    };
  }
}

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
                MaterialPageRoute(builder: (_) => ChatThreadPage(seller: chat.$1)),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class ChatThreadPage extends StatelessWidget {
  const ChatThreadPage({super.key, required this.seller});

  final String seller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(seller), actions: [IconButton(onPressed: () {}, icon: const Icon(Icons.storefront))]),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: const [
                _Bubble(text: 'Hi, is this item still available?', mine: true),
                _Bubble(text: 'Yes. I can dispatch today after escrow payment is confirmed.', mine: false),
                _Bubble(text: 'Great. Please send the black color and use door delivery.', mine: true),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 14),
            child: Row(
              children: [
                IconButton.filledTonal(onPressed: () {}, icon: const Icon(Icons.add_photo_alternate)),
                const SizedBox(width: 8),
                const Expanded(
                  child: TextField(
                    decoration: InputDecoration(hintText: 'Message seller', border: OutlineInputBorder()),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton.filled(onPressed: () {}, icon: const Icon(Icons.send)),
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
        child: Text(text, style: TextStyle(color: mine ? Colors.white : Colors.black87)),
      ),
    );
  }
}

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final nameController = TextEditingController(text: 'Ama Mensah');
  final locationController = TextEditingController(text: 'Osu, Accra');
  final phoneController = TextEditingController(text: '+233 24 000 0000');

  @override
  void dispose() {
    nameController.dispose();
    locationController.dispose();
    phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text('Profile', style: Theme.of(context).textTheme.headlineSmall),
        const SizedBox(height: 16),
        Row(
          children: [
            const CircleAvatar(radius: 34, child: Icon(Icons.person, size: 36)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(nameController.text, style: Theme.of(context).textTheme.titleLarge),
                  Text(locationController.text),
                ],
              ),
            ),
            IconButton.filledTonal(onPressed: () {}, icon: const Icon(Icons.qr_code_2)),
          ],
        ),
        const SizedBox(height: 18),
        TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Full name', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: locationController, decoration: const InputDecoration(labelText: 'Delivery area', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        TextField(controller: phoneController, decoration: const InputDecoration(labelText: 'Mobile money number', border: OutlineInputBorder())),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => setState(() {}),
          icon: const Icon(Icons.save),
          label: const Text('Save profile'),
        ),
        const SizedBox(height: 18),
        const _ProfileStatRow(label: 'Escrow orders', value: '12'),
        const _ProfileStatRow(label: 'Following sellers', value: '48'),
        const _ProfileStatRow(label: 'Group-buy savings', value: 'GH₵820'),
      ],
    );
  }
}

class _ProfileStatRow extends StatelessWidget {
  const _ProfileStatRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(label),
        trailing: Text(value, style: Theme.of(context).textTheme.titleMedium),
      ),
    );
  }
}
