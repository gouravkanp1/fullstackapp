import 'package:flutter/material.dart';
import 'chat_detail_screen.dart';

class ChatScreen extends StatefulWidget {
  const ChatScreen({super.key});

  @override
  State<ChatScreen> createState() => _ChatScreenState();
}

class _ChatScreenState extends State<ChatScreen> {
  final List<ChatUser> _recentUsers = [
    ChatUser(
      name: 'Emma Ballery',
      message: 'Hello how are you?',
      time: '23 min',
      avatar: 'assets/images/default_profile.jpg',
      unread: false,
    ),
    ChatUser(
      name: 'Chad Griffin',
      message: 'You interest the pet...',
      time: '30 min',
      avatar: 'assets/images/default_profile.jpg',
      unread: true,
    ),
    ChatUser(
      name: 'Cara Bush',
      message: 'Thats pretty and on...',
      time: '54 min',
      avatar: 'assets/images/default_profile.jpg',
      unread: false,
    ),
    ChatUser(
      name: 'Barry Olsen',
      message: 'What are you coming...',
      time: '23 min',
      avatar: 'assets/images/default_profile.jpg',
      unread: false,
    ),
    ChatUser(
      name: 'Glenn Johnson',
      message: 'See you tomorrow',
      time: '1 hour',
      avatar: 'assets/images/default_profile.jpg',
      unread: false,
    ),
    ChatUser(
      name: 'Sarah Miller',
      message: 'Thanks for your help!',
      time: '2 hours',
      avatar: 'assets/images/default_profile.jpg',
      unread: false,
    ),
  ];

  final List<ChatUser> _activeUsers = [
    ChatUser(
      name: 'Emma',
      message: '',
      time: '',
      avatar: 'assets/images/default_profile.jpg',
      unread: false,
    ),
    ChatUser(
      name: 'Chad',
      message: '',
      time: '',
      avatar: 'assets/images/default_profile.jpg',
      unread: false,
    ),
    ChatUser(
      name: 'Cara',
      message: '',
      time: '',
      avatar: 'assets/images/default_profile.jpg',
      unread: false,
    ),
    ChatUser(
      name: 'Barry',
      message: '',
      time: '',
      avatar: 'assets/images/default_profile.jpg',
      unread: false,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Chat'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        elevation: 0,
        // actions: [
        //   IconButton(
        //     icon: const Icon(Icons.search),
        //     onPressed: () {},
        //   ),
        // ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildActivitiesSection(),
          _buildMessagesSection(),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {},
        backgroundColor: Theme.of(context).primaryColor,
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildActivitiesSection() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Padding(
            padding: EdgeInsets.only(left: 8.0, bottom: 12.0),
            child: Text(
              'Activities',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
          SizedBox(
            height: 80,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _activeUsers.length,
              itemBuilder: (context, index) {
                return _buildActiveUserItem(_activeUsers[index]);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveUserItem(ChatUser user) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              border: Border.all(color: Theme.of(context).primaryColor, width: 2),
              borderRadius: BorderRadius.circular(30),
            ),
            child: CircleAvatar(
              radius: 24,
              backgroundImage: AssetImage(user.avatar),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            user.name,
            style: const TextStyle(fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildMessagesSection() {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.only(top: 16),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(30),
            topRight: Radius.circular(30),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 24.0, bottom: 12.0),
              child: Text(
                'Messages',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: _recentUsers.length,
                itemBuilder: (context, index) {
                  return _buildChatItem(_recentUsers[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildChatItem(ChatUser user) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ChatDetailScreen(user: user),
          ),
        );
      },
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundImage: AssetImage(user.avatar),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    user.name,
                    style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    user.message,
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  user.time,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey[600],
                  ),
                ),
                const SizedBox(height: 4),
                if (user.unread)
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: Theme.of(context).primaryColor,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class ChatUser {
  final String name;
  final String message;
  final String time;
  final String avatar;
  final bool unread;

  ChatUser({
    required this.name,
    required this.message,
    required this.time,
    required this.avatar,
    required this.unread,
  });
}