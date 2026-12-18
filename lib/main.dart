import 'package:material_ui/material_ui.dart';

void main() => runApp(const MyApp());

const kPrimary = Color(0xFF1F4E5F);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AMC Ass1',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: kPrimary),
      builder: (context, child) => ColoredBox(
        color: const Color(0xFFD5DBDE),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: ClipRect(child: child),
          ),
        ),
      ),
      home: const HomePage(),
    );
  }
}

class Message {
  final String text;
  final bool isMe;
  const Message(this.text, this.isMe);
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _scaffoldKey = GlobalKey<ScaffoldState>();
  final _input = TextEditingController();
  final _scroll = ScrollController();
  final _focus = FocusNode();
  bool _chatOpen = true;

  final List<Message> _messages = [
    const Message('Hello! Welcome to the AMC app.', false),
    const Message('Hi! Testing the chat interface.', false),
  ];

  void _send() {
    final text = _input.text.trim();
    if (text.isEmpty) return;
    setState(() => _messages.add(Message(text, true)));
    _input.clear();
    _focus.requestFocus();
    _scrollDown();

    Future.delayed(const Duration(milliseconds: 700), () {
      if (!mounted) return;
      setState(() => _messages.add(Message(_reply(text), false)));
      _scrollDown();
    });
  }

  String _reply(String text) {
    final t = text.toLowerCase();
    if (t.contains('hello') || t.contains('hi')) return 'Hi! How can I help you?';
    if (t.contains('thank')) return "You're welcome!";
    if (t.contains('bye')) return 'Goodbye! Take care.';
    return 'I received your message.';
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!_scroll.hasClients) return;
      _scroll.animateTo(
        _scroll.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  @override
  void dispose() {
    _input.dispose();
    _scroll.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: Colors.white,
      drawer: _buildDrawer(),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, size) {
            final h = size.maxHeight;
            return Stack(
              children: [
                // Burger menu
                Positioned(
                  top: 12,
                  left: 12,
                  child: IconButton.outlined(
                    iconSize: 32,
                    tooltip: 'Menu',
                    style: IconButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    icon: const Icon(Icons.menu),
                    onPressed: () => _scaffoldKey.currentState!.openDrawer(),
                  ),
                ),

                Positioned(
                  top: 18,
                  left: 0,
                  right: 0,
                  child: const Text(
                    'AMC App',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: kPrimary,
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),

                Positioned(
                  top: 12,
                  right: 12,
                  child: IconButton(
                    icon: const Icon(Icons.account_circle_outlined),
                    color: kPrimary,
                    tooltip: 'Profile',
                    onPressed: () {},
                  ),
                ),

                if (_chatOpen)
                  Positioned(
                    left: 36,
                    right: 100,
                    bottom: h * 0.08,
                    height: h * 0.56,
                    child: _buildChatBox(),
                  ),

                // Chat box pointer
                if (_chatOpen)
                  Positioned(
                    right: 82,
                    bottom: h * 0.30 + 22,
                    child: CustomPaint(
                      size: const Size(19, 20),
                      painter: TailPainter(),
                    ),
                  ),

                Positioned(
                  right: 16,
                  bottom: h * 0.30,
                  child: SizedBox(
                    width: 64,
                    height: 64,
                    child: FloatingActionButton(
                      shape: const CircleBorder(),
                      backgroundColor: kPrimary,
                      foregroundColor: Colors.white,
                      tooltip: _chatOpen ? 'Close chat' : 'Open chat',
                      onPressed: () => setState(() => _chatOpen = !_chatOpen),
                      child: Icon(_chatOpen ? Icons.close : Icons.chat_bubble),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _buildChatBox() {
    return Material(
      color: const Color(0xFFF3F6F7),
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: kPrimary, width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 10, top: 8, right: 4),
            child: Row(
              children: [
                const Icon(Icons.smart_toy_outlined,
                    size: 18, color: kPrimary),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Chat',
                    style: TextStyle(
                      color: kPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                IconButton(
                  iconSize: 18,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  tooltip: 'Close popup',
                  icon: const Icon(Icons.close, color: kPrimary),
                  onPressed: () => setState(() => _chatOpen = false),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView.builder(
              controller: _scroll,
              padding: const EdgeInsets.all(10),
              itemCount: _messages.length,
              itemBuilder: (context, i) {
                final m = _messages[i];
                return Align(
                  alignment: m.isMe
                      ? Alignment.centerRight
                      : Alignment.centerLeft,
                  child: Container(
                    constraints: const BoxConstraints(maxWidth: 190),
                    margin: const EdgeInsets.symmetric(vertical: 4),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: m.isMe ? kPrimary : Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      m.text,
                      style: TextStyle(
                        color: m.isMe ? Colors.white : Colors.black87,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
          const Divider(height: 1, color: kPrimary),
          // Message input
          Padding(
            padding: const EdgeInsets.only(left: 12, right: 4),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _input,
                    focusNode: _focus,
                    decoration: const InputDecoration(
                      hintText: 'Type a message',
                      border: InputBorder.none,
                    ),
                    onSubmitted: (_) => _send(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: kPrimary),
                  onPressed: _send,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawer() {
    const items = {
      'Home': Icons.home,
      'Profile': Icons.person,
      'Settings': Icons.settings,
      'About': Icons.info,
    };
    return Drawer(
      width: 260,
      child: ListView(
        children: [
          const Padding(
            padding: EdgeInsets.all(16),
            child: Text('Menu', style: TextStyle(fontSize: 24)),
          ),
          for (final item in items.entries)
            ListTile(
              leading: Icon(item.value),
              title: Text(item.key),
              onTap: () {
                _scaffoldKey.currentState!.closeDrawer();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text('${item.key} selected')),
                );
              },
            ),
        ],
      ),
    );
  }
}

class TailPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 0)
      ..lineTo(size.width, size.height / 2)
      ..lineTo(0, size.height);
    canvas.drawPath(path, Paint()..color = const Color(0xFFF3F6F7));
    canvas.drawPath(
      path,
      Paint()
        ..color = kPrimary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
