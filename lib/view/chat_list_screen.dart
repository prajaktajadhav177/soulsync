import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart'; 
import 'chat_screen.dart';

class ChatListScreen extends StatefulWidget {
  final List<Map<String, dynamic>> matches;

  const ChatListScreen({required this.matches, Key? key}) : super(key: key);

  @override
  State<ChatListScreen> createState() => _ChatListScreenState();
}

class _ChatListScreenState extends State<ChatListScreen> {
  List<Map<String, dynamic>> _displayedMatches = [];
  bool _isLoading = true;
  String _searchQuery = "";

  final Map<String, Map<String, dynamic>> lastMessages = {
    'Alice': {
      'text': "Hey, how are you?",
      'time': "10:45 AM",
      'unread': 2,
      'online': true,
    },
    'Bob': {
      'text': "Let's meet tomorrow!",
      'time': "Yesterday",
      'unread': 0,
      'online': false,
    },
    'Catherine': {
      'text': "Got your message :)",
      'time': "Mon",
      'unread': 1,
      'online': true,
    },
  };

  @override
  void initState() {
    super.initState();
    _loadChats();
  }

  Future<void> _loadChats() async {
    await Future.delayed(const Duration(seconds: 2));
    setState(() {
      _displayedMatches = widget.matches;
      _isLoading = false;
    });
  }

  void _filterChats(String query) {
    final filtered = widget.matches.where((match) {
      final name = match['name'].toLowerCase();
      final input = query.toLowerCase();
      return name.contains(input);
    }).toList();

    setState(() {
      _searchQuery = query;
      _displayedMatches = filtered;
    });
  }

  void _deleteChat(int index) {
    final removed = _displayedMatches[index];
    setState(() {
      _displayedMatches.removeAt(index);
      widget.matches.removeWhere((match) => match['name'] == removed['name']);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Chat with ${removed['name']} deleted')),
    );
  }

  Widget _buildShimmerItem() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
      child: Shimmer.fromColors(
        baseColor: Colors.grey.shade300,
        highlightColor: Colors.grey.shade100,
        child: Row(
          children: [
            const CircleAvatar(radius: 28, backgroundColor: Colors.white),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(height: 16, width: 150, color: Colors.white),
                  const SizedBox(height: 8),
                  Container(height: 14, width: 200, color: Colors.white),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: _buildSearchField(),
        backgroundColor: Colors.pink.shade400,
        elevation: 6,
        actions: _searchQuery.isEmpty
            ? [
                IconButton(
                  icon: const Icon(Icons.search),
                  tooltip: 'Search Chats',
                  onPressed: () {
                    setState(() {
                      _searchQuery = '';
                    });
                  },
                ),
              ]
            : [
                IconButton(
                  icon: const Icon(Icons.clear),
                  tooltip: 'Clear Search',
                  onPressed: () {
                    _filterChats('');
                  },
                )
              ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadChats,
        child: _isLoading
            ? ListView.builder(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: 6,
                itemBuilder: (_, __) => _buildShimmerItem(),
              )
            : _displayedMatches.isEmpty
                ? Center(
                    child: Text(
                      'No chats found',
                      style: TextStyle(
                        fontSize: 18,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    itemCount: _displayedMatches.length,
                    itemBuilder: (context, index) {
                      final match = _displayedMatches[index];
                      final lastMessage = lastMessages[match['name']] ?? {
                        'text': 'No messages yet',
                        'time': '',
                        'unread': 0,
                        'online': false,
                      };

                      return Dismissible(
                        key: Key(match['name']),
                        direction: DismissDirection.endToStart,
                        background: Container(
                          alignment: Alignment.centerRight,
                          padding: const EdgeInsets.only(right: 20),
                          color: Colors.red.shade400,
                          child: const Icon(Icons.delete, color: Colors.white, size: 32),
                        ),
                        onDismissed: (direction) {
                          _deleteChat(index);
                        },
                        child: Card(
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                          elevation: 2,
                          margin: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(vertical: 8, horizontal: 16),
                            leading: Stack(
                              children: [
                                CircleAvatar(
                                  radius: 28,
                                  backgroundImage: AssetImage(match['image']),
                                  backgroundColor: Colors.grey.shade300,
                                ),
                                if (lastMessage['online'] == true)
                                  Positioned(
                                    bottom: 2,
                                    right: 2,
                                    child: Container(
                                      width: 14,
                                      height: 14,
                                      decoration: BoxDecoration(
                                        color: Colors.greenAccent.shade400,
                                        shape: BoxShape.circle,
                                        border: Border.all(color: Colors.white, width: 2),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.greenAccent.shade400.withOpacity(0.7),
                                            blurRadius: 4,
                                            spreadRadius: 1,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            title: Text(
                              match['name'],
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                              ),
                            ),
                            subtitle: Text(
                              lastMessage['text'],
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey.shade700,
                              ),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  lastMessage['time'],
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.grey.shade600,
                                    fontWeight: FontWeight.w400,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                if (lastMessage['unread'] > 0)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: Colors.pink.shade400,
                                      borderRadius: BorderRadius.circular(12),
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.pink.shade300.withOpacity(0.6),
                                          blurRadius: 4,
                                          offset: const Offset(0, 2),
                                        ),
                                      ],
                                    ),
                                    child: Text(
                                      lastMessage['unread'].toString(),
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ChatScreen(
                                    matchName: match['name'],
                                    matchImage: match['image'],
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      );
                    },
                  ),
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.pink.shade400,
        child: const Icon(Icons.chat_bubble_outline, size: 28),
        tooltip: 'Start New Chat',
        onPressed: () {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("New chat creation coming soon!")),
          );
        },
      ),
    );
  }

  Widget _buildSearchField() {
    return TextField(
      autofocus: true,
      cursorColor: Colors.white,
      style: const TextStyle(color: Colors.white, fontSize: 18),
      decoration: const InputDecoration(
        hintText: 'Search chats...',
        hintStyle: TextStyle(color: Colors.white70),
        border: InputBorder.none,
      ),
      onChanged: (value) {
        _filterChats(value);
      },
    );
  }
}
