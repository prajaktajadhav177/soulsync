import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ChatScreen extends StatefulWidget {
  final String matchName;
  final String matchImage;

  const ChatScreen({required this.matchName, required this.matchImage, Key? key}) : super(key: key);

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<Map<String, String>> messages = [];
  final TextEditingController controller = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  bool isPickingImage = false;


  final Map<String, String> chatbotReplies = {
    'hi': "Hey there! 😊",
    'hello': "Hello! How's your day going?",
    'how are you': "I'm great! What about you?",
    'what do you do': "I'm a software engineer. What about you?",
    'hobbies': "I love reading, music, and hiking!",
    'your favorite movie': "I love romantic comedies. What's yours?",
    'looking for': "I'm here to find a meaningful connection ❤️",
    'you single': "Yes, I am. Are you? 😊",
  };

  void sendMessage() {
    final text = controller.text.trim();
    if (text.isNotEmpty) {
      setState(() {
        messages.add({'sender': 'user', 'text': text});
        controller.clear();
      });

      Future.delayed(const Duration(milliseconds: 500), () {
        generateBotReply(text);
      });
    }
  }

  void generateBotReply(String userMessage) {
    final lower = userMessage.toLowerCase();
    String reply = chatbotReplies.entries.firstWhere(
      (entry) => lower.contains(entry.key),
      orElse: () => const MapEntry('', "That's interesting! Tell me more 😊"),
    ).value;

    if (reply.isEmpty) {
      reply = "That's interesting! Tell me more 😊";
    }

    setState(() {
      messages.add({'sender': 'bot', 'text': reply});
    });
  }

  Future<void> pickImage() async {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        messages.add({'sender': 'user', 'text': '[Image]'});
        messages.add({'sender': 'bot', 'text': "Nice picture! 😍"});
      });
      // In real app, you might show the actual image in the chat
    }
  }

  Widget buildMessage(Map<String, String> message) {
    bool isUser = message['sender'] == 'user';
    bool isImage = message['text'] == '[Image]';

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 6),
        padding: isImage ? EdgeInsets.zero : const EdgeInsets.all(14),
        constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
        decoration: isImage
            ? null
            : BoxDecoration(
                gradient: isUser
                    ? const LinearGradient(
                        colors: [Color(0xFFFFA3C4), Color(0xFFFF6F91)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : const LinearGradient(
                        colors: [Color(0xFFE1E8F0), Color(0xFFB0BEC5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 0),
                  bottomRight: Radius.circular(isUser ? 0 : 16),
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    offset: const Offset(0, 1),
                    blurRadius: 3,
                  ),
                ],
              ),
        child: isImage
            ? ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(
                  // Using File requires dart:io, so we need to import and convert XFile to File
                  // We'll do it here:
                  File(message['text'] == '[Image]' ? '' : ''), // placeholder
                  errorBuilder: (context, error, stackTrace) => Container(
                    width: 150,
                    height: 150,
                    color: Colors.grey.shade300,
                    alignment: Alignment.center,
                    child: const Text('Image unavailable'),
                  ),
                ),
              )
            : Text(
                message['text'] ?? '',
                style: TextStyle(
                  fontSize: 16,
                  color: isUser ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.w500,
                ),
              ),
      ),
    );
  }

  // For actual image display, we need to store picked image path. Let's fix that.

  List<XFile> pickedImages = [];

  Future<void> pickAndSendImage() async {
  if (isPickingImage) return; // Ignore if already picking
  isPickingImage = true;

  try {
    final XFile? image = await _picker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      setState(() {
        pickedImages.add(image);
        messages.add({'sender': 'user', 'text': 'image_${pickedImages.length - 1}'});
      });

      Future.delayed(const Duration(milliseconds: 500), () {
        generateBotReply("Nice picture!");
      });
    }
  } catch (e) {
    print('Image picker error: $e');
  } finally {
    isPickingImage = false;
  }
}


  Widget buildMessageWithImage(Map<String, String> message) {
    bool isUser = message['sender'] == 'user';
    String text = message['text'] ?? '';

    if (text.startsWith('image_')) {
      int index = int.tryParse(text.split('_')[1]) ?? -1;
      if (index >= 0 && index < pickedImages.length) {
        return Align(
          alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
          child: Container(
            margin: const EdgeInsets.symmetric(vertical: 6),
            constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.6),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.file(
                File(pickedImages[index].path),
                fit: BoxFit.cover,
              ),
            ),
          ),
        );
      }
    }

    // fallback to text message bubble
    return buildMessage(message);
  }

  void navigateToCallScreen(bool isVideoCall) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CallScreen(
          callerName: widget.matchName,
          callerImage: widget.matchImage,
          isVideoCall: isVideoCall,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFFF0F5),
      appBar: AppBar(
        backgroundColor: const Color(0xFFFF6F91),
        elevation: 4,
        titleSpacing: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 22,
              backgroundImage: AssetImage(widget.matchImage),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                widget.matchName,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  shadows: [Shadow(color: Colors.black26, offset: Offset(1, 1), blurRadius: 2)],
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.video_call, size: 28),
              tooltip: 'Video Call',
              onPressed: () {
                navigateToCallScreen(true);
              },
            ),
            IconButton(
              icon: const Icon(Icons.call, size: 24),
              tooltip: 'Voice Call',
              onPressed: () {
                navigateToCallScreen(false);
              },
            ),
          ],
        ),
      ),
      body: Container(
        decoration:const BoxDecoration(
        gradient: LinearGradient(
          colors: [
          Color.fromARGB(255, 246, 243, 243),
                Color.fromARGB(255, 234, 17, 74),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
        child: Column(
          children: [
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                itemCount: messages.length,
                itemBuilder: (context, index) => buildMessageWithImage(messages[index]),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.15),
                    blurRadius: 12,
                    offset: const Offset(0, -2),
                  ),
                ],
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(24),
                  topRight: Radius.circular(24),
                ),
              ),
              child: Row(
                children: [
                  IconButton(
          icon: const Icon(Icons.photo, color: Colors.pink),
          tooltip: 'Send Photo',
          onPressed: isPickingImage ? null : pickAndSendImage,
        ),
        
                  Expanded(
                    child: TextField(
                      controller: controller,
                      decoration: InputDecoration(
                        hintText: "Type something sweet...",
                        filled: true,
                        fillColor: Colors.pink.shade50,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                      ),
                      style: const TextStyle(fontSize: 16),
                      textCapitalization: TextCapitalization.sentences,
                    ),
                  ),
                  const SizedBox(width: 8),
                  CircleAvatar(
                    backgroundColor: const Color(0xFFFF6F91),
                    radius: 24,
                    child: IconButton(
                      icon: const Icon(Icons.send, color: Colors.white),
                      onPressed: sendMessage,
                    ),
                  ),
                ],
              ),
            )
          ],
        ),
      ),
    );
  }
}

// --- CallScreen implementation ---



class CallScreen extends StatelessWidget {
  final String callerName;
  final String callerImage;
  final bool isVideoCall;

  const CallScreen({
    required this.callerName,
    required this.callerImage,
    required this.isVideoCall,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // For video call, show caller image fullscreen with controls overlay
      backgroundColor: Colors.black,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              callerImage,
              fit: BoxFit.cover,
            ),
          ),
          Container(
            color: Colors.black54,
          ),
          SafeArea(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Caller info + call type
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                  child: Column(
                    children: [
                      Text(
                        callerName,
                        style: const TextStyle(color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        isVideoCall ? 'Video Calling...' : 'Voice Calling...',
                        style: const TextStyle(color: Colors.white70, fontSize: 18),
                      ),
                    ],
                  ),
                ),
                // Controls (mute, end, speaker)
                Padding(
                  padding: const EdgeInsets.only(bottom: 40),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _CallControlButton(icon: Icons.mic_off, label: 'Mute', onPressed: () {}),
                      _CallControlButton(
                        icon: Icons.call_end,
                        label: 'End',
                        backgroundColor: Colors.red,
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                      _CallControlButton(icon: Icons.volume_up, label: 'Speaker', onPressed: () {}),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _CallControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onPressed;
  final Color backgroundColor;

  const _CallControlButton({
    required this.icon,
    required this.label,
    required this.onPressed,
    this.backgroundColor = Colors.grey,
    Key? key,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        CircleAvatar(
          radius: 30,
          backgroundColor: backgroundColor,
          child: IconButton(
            icon: Icon(icon, color: Colors.white),
            onPressed: onPressed,
            iconSize: 28,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          label,
          style: const TextStyle(color: Colors.white70),
        ),
      ],
    );
  }
}
