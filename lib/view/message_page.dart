import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intern_task/view/profile_search_screen.dart';
import 'chat_screen.dart';

class MessagePage extends StatefulWidget {
  @override
  _MessagePageState createState() => _MessagePageState();
}

class _MessagePageState extends State<MessagePage> {
  final Color _primaryColor = Color.fromARGB(255, 238, 84, 197);

  final TextEditingController _searchController = TextEditingController();
  List<Map<String, String>> matches = [
    {
      "name": "Aditi",
      "image": "assets/image1.jpg",
      "lastMessage": "Hey there! 😊",
      "time": "12:30 PM",
      "unread": "2",
      "status": "Online",
    },
    {
      "name": "Riya",
      "image": "assets/image2.jpg",
      "lastMessage": "Let's meet this weekend!",
      "time": "Yesterday",
      "unread": "0",
      "status": "Last seen 3 hours ago",
    },
    {
      "name": "Megha",
      "image": "assets/image3.jpg",
      "lastMessage": "I love that place too!",
      "time": "2 days ago",
      "unread": "5",
      "status": "Online",
    },
    {
      "name": "Sneha",
      "image": "assets/image4.jpg",
      "lastMessage": "Thanks for the compliment 💕",
      "time": "1 week ago",
      "unread": "0",
      "status": "Last seen yesterday",
    },
    {
      "name": "Tina",
      "image": "assets/image5.jpg",
      "lastMessage": "You're funny 😂",
      "time": "2 weeks ago",
      "unread": "0",
      "status": "Last seen 2 days ago",
    },
  ];

  List<Map<String, String>> filteredMatches = [];

  @override
  void initState() {
    super.initState();
    filteredMatches = List.from(matches);
    _searchController.addListener(_filterChats);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterChats() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      filteredMatches = matches.where((chat) {
        final name = chat['name']!.toLowerCase();
        final lastMessage = chat['lastMessage']!.toLowerCase();
        return name.contains(query) || lastMessage.contains(query);
      }).toList();
    });
  }

  Future<void> _refreshChats() async {
    // Simulate fetching new data with delay
    await Future.delayed(Duration(seconds: 2));

    // For demo, we just shuffle the list
    setState(() {
      matches.shuffle();
      _filterChats(); // Apply filter after refresh
    });
  }

  void _deleteChat(int index) {
    final removedChat = filteredMatches[index];
    setState(() {
      matches.removeWhere((chat) => chat['name'] == removedChat['name']);
      filteredMatches.removeAt(index);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Deleted chat with ${removedChat['name']}'),
        action: SnackBarAction(
          label: 'Undo',
          onPressed: () {
            setState(() {
              matches.add(removedChat);
              _filterChats();
            });
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
  backgroundColor: Colors.transparent,
  floatingActionButton: FloatingActionButton(
    backgroundColor: _primaryColor,
    child: Icon(Icons.search),
    onPressed: () {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => ProfileSearchScreen()),
      );
    },
  ),
  body: Container(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        colors: [
           Color.fromARGB(255, 246, 243, 243),
                Color.fromARGB(255, 234, 17, 74),
        ],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
    ),
    child: SafeArea(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Moved "Messages" title into body
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
            child: Text(
              "Messages",
              style: GoogleFonts.nunito(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: const Color.fromARGB(255, 235, 5, 128),
              ),
            ),
          ),

          // Search bar
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: "Search chats...",
                focusedBorder: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search, color: _primaryColor),
                filled: true,
                fillColor: _primaryColor.withOpacity(0.1),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(30),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),

          // Chat list
          Expanded(
            child: RefreshIndicator(
              onRefresh: _refreshChats,
              child: filteredMatches.isEmpty
                  ? Center(
                      child: Text(
                        "No chats found",
                        style: TextStyle(
                          color: Colors.grey[300],
                          fontSize: 16,
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.symmetric(vertical: 8),
                      itemCount: filteredMatches.length,
                      separatorBuilder: (context, index) => Divider(
                        height: 1,
                        indent: 80,
                        endIndent: 16,
                        color: Colors.grey[300],
                      ),
                      itemBuilder: (context, index) {
                        final match = filteredMatches[index];
                        return Dismissible(
                          key: ValueKey(match['name']),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: 20),
                            color: Colors.redAccent,
                            child: const Icon(Icons.delete, color: Colors.white),
                          ),
                          confirmDismiss: (direction) async {
                            return await showDialog(
                              context: context,
                              builder: (ctx) => AlertDialog(
                                title: const Text('Delete Chat'),
                                content: Text(
                                  'Are you sure you want to delete chat with ${match['name']}?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.of(ctx).pop(false),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () => Navigator.of(ctx).pop(true),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                          },
                          onDismissed: (direction) => _deleteChat(index),
                          child: _buildChatItem(match, context),
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    ),
  ),
);

  }

  Widget _buildChatItem(Map<String, String> match, BuildContext context) {
    bool hasUnread = match["unread"] != "0";

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChatScreen(
              matchName: match["name"]!,
              matchImage: match["image"]!,
            ),
          ),
        );
      },
      splashColor: _primaryColor.withOpacity(0.1),
      highlightColor: _primaryColor.withOpacity(0.05),
      child: Container(
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: hasUnread ? Colors.white : Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            if (hasUnread)
              BoxShadow(
                color: _primaryColor.withOpacity(0.15),
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
          ],
        ),
        child: Row(
          children: [
            Stack(
              alignment: Alignment.bottomRight,
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundImage: AssetImage(match["image"]!),
                ),
                Container(
                  width: 14,
                  height: 14,
                  decoration: BoxDecoration(
                    color: Colors.green,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: Colors.white,
                      width: 2,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Name and time row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            match["name"]!,
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight:
                                  hasUnread ? FontWeight.w700 : FontWeight.w600,
                              color: hasUnread ? Colors.black : Colors.grey[700],
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            match["status"] ?? "",
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey[500],
                              fontStyle: FontStyle.italic,
                            ),
                          ),
                        ],
                      ),
                      Text(
                        match["time"]!,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 6),

                  // Last message and unread count row
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          match["lastMessage"]!,
                          style: TextStyle(
                            fontSize: 14,
                            color: hasUnread ? Colors.black87 : Colors.grey[600],
                            fontWeight:
                                hasUnread ? FontWeight.w500 : FontWeight.normal,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      if (hasUnread)
                        AnimatedContainer(
                          duration: Duration(milliseconds: 300),
                          margin: EdgeInsets.only(left: 8),
                          padding:
                              EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _primaryColor,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            match["unread"]!,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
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
}
