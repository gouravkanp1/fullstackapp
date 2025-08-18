// // ignore_for_file: deprecated_member_use

// import 'package:flutter/material.dart';

// class ChatScreen extends StatefulWidget {
//   const ChatScreen({super.key});

//   @override
//   State<ChatScreen> createState() => _ChatScreenState();
// }

// class _ChatScreenState extends State<ChatScreen> {
//   final TextEditingController _messageController = TextEditingController();
//   final List<ChatMessage> _messages = [
//     ChatMessage(
//       text: 'Hello! How can I help you today?',
//       isMe: false,
//       time: DateTime.now().subtract(const Duration(minutes: 5)),
//     ),
//     ChatMessage(
//       text: 'I have a question about my account',
//       isMe: true,
//       time: DateTime.now().subtract(const Duration(minutes: 4)),
//     ),
//     ChatMessage(
//       text: 'Sure, I\'d be happy to help with your account. What specific information do you need?',
//       isMe: false,
//       time: DateTime.now().subtract(const Duration(minutes: 3)),
//     ),
//     ChatMessage(
//       text: 'I want to update my profile information',
//       isMe: true,
//       time: DateTime.now().subtract(const Duration(minutes: 2)),
//     ),
//     ChatMessage(
//       text: 'You can update your profile by going to the Profile tab and tapping on the Edit button.',
//       isMe: false,
//       time: DateTime.now().subtract(const Duration(minutes: 1)),
//     ),
//   ];

//   @override
//   void dispose() {
//     _messageController.dispose();
//     super.dispose();
//   }

//   void _handleSendMessage() {
//     if (_messageController.text.trim().isEmpty) return;

//     setState(() {
//       _messages.add(ChatMessage(
//         text: _messageController.text.trim(),
//         isMe: true,
//         time: DateTime.now(),
//       ));
//     });

//     _messageController.clear();

//     // Simulate a response after a short delay
//     Future.delayed(const Duration(seconds: 1), () {
//       if (!mounted) return;
//       setState(() {
//         _messages.add(ChatMessage(
//           text: 'Thanks for your message! Our team will get back to you soon.',
//           isMe: false,
//           time: DateTime.now(),
//         ));
//       });
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: const Text('Chat Support'),
//         backgroundColor: Theme.of(context).colorScheme.inversePrimary,
//       ),
//       body: Column(
//         children: [
//           Expanded(
//             child: ListView.builder(
//               reverse: true,
//               padding: const EdgeInsets.all(16),
//               itemCount: _messages.length,
//               itemBuilder: (context, index) {
//                 final message = _messages[_messages.length - 1 - index];
//                 return _buildMessageBubble(message);
//               },
//             ),
//           ),
//           _buildMessageInput(),
//         ],
//       ),
//     );
//   }

//   Widget _buildMessageBubble(ChatMessage message) {
//     final isMe = message.isMe;
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 8.0),
//       child: Row(
//         mainAxisAlignment: isMe ? MainAxisAlignment.end : MainAxisAlignment.start,
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           if (!isMe) _buildAvatar(),
//           const SizedBox(width: 8),
//           Flexible(
//             child: Column(
//               crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
//               children: [
//                 Container(
//                   padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
//                   decoration: BoxDecoration(
//                     color: isMe ? Theme.of(context).primaryColor : Colors.grey[300],
//                     borderRadius: BorderRadius.circular(20),
//                   ),
//                   child: Text(
//                     message.text,
//                     style: TextStyle(
//                       color: isMe ? Colors.white : Colors.black,
//                     ),
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   _formatTime(message.time),
//                   style: TextStyle(
//                     fontSize: 12,
//                     color: Colors.grey[600],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           const SizedBox(width: 8),
//           if (isMe) _buildUserAvatar(),
//         ],
//       ),
//     );
//   }

//   Widget _buildAvatar() {
//     return const CircleAvatar(
//       radius: 20,
//       backgroundColor: Colors.blue,
//       child: Icon(
//         Icons.support_agent,
//         color: Colors.white,
//         size: 20,
//       ),
//     );
//   }

//   Widget _buildUserAvatar() {
//     return const CircleAvatar(
//       radius: 20,
//       backgroundColor: Colors.deepPurple,
//       child: Icon(
//         Icons.person,
//         color: Colors.white,
//         size: 20,
//       ),
//     );
//   }

//   Widget _buildMessageInput() {
//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
//       decoration: BoxDecoration(
//         color: Colors.white,
//         boxShadow: [
//           BoxShadow(
//             color: Colors.grey.withOpacity(0.2),
//             spreadRadius: 1,
//             blurRadius: 3,
//             offset: const Offset(0, -1),
//           ),
//         ],
//       ),
//       child: Row(
//         children: [
//           IconButton(
//             icon: const Icon(Icons.attach_file),
//             onPressed: () {},
//           ),
//           Expanded(
//             child: TextField(
//               controller: _messageController,
//               decoration: const InputDecoration(
//                 hintText: 'Type a message...',
//                 border: InputBorder.none,
//               ),
//               textCapitalization: TextCapitalization.sentences,
//             ),
//           ),
//           IconButton(
//             icon: const Icon(Icons.send),
//             color: Theme.of(context).primaryColor,
//             onPressed: _handleSendMessage,
//           ),
//         ],
//       ),
//     );
//   }

//   String _formatTime(DateTime time) {
//     return '${time.hour.toString().padLeft(2, '0')}:${time.minute.toString().padLeft(2, '0')}';
//   }
// }

// class ChatMessage {
//   final String text;
//   final bool isMe;
//   final DateTime time;

//   ChatMessage({
//     required this.text,
//     required this.isMe,
//     required this.time,
//   });
// }