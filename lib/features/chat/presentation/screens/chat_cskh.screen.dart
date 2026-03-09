import 'package:flutter/material.dart';
import 'package:vnb_ban_hang/core/res/app.context.extension.dart';

class ChatCSKHScreen extends StatefulWidget {
  const ChatCSKHScreen({super.key});

  @override
  State<ChatCSKHScreen> createState() => _ChatCSKHScreenState();
}

class _ChatCSKHScreenState extends State<ChatCSKHScreen> {
  final TextEditingController _messageController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<Map<String, dynamic>> _messages = [];
  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _loadInitialMessages();
  }

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _loadInitialMessages() {
    // Mock initial messages
    _messages.addAll([
      {
        'id': '1',
        'text': 'Xin chào! Tôi có thể giúp gì cho bạn?',
        'isFromUser': false,
        'timestamp': DateTime.now().subtract(const Duration(minutes: 5)),
        'senderName': 'CSKH VNB',
        'senderAvatar': 'https://via.placeholder.com/40',
      },
      {
        'id': '2',
        'text': 'Chào bạn, tôi muốn hỏi về sản phẩm vợt cầu lông',
        'isFromUser': true,
        'timestamp': DateTime.now().subtract(const Duration(minutes: 4)),
        'senderName': 'Bạn',
        'senderAvatar': null,
      },
      {
        'id': '3',
        'text': 'Tôi rất sẵn lòng giúp bạn! Bạn quan tâm đến vợt cầu lông nào?',
        'isFromUser': false,
        'timestamp': DateTime.now().subtract(const Duration(minutes: 3)),
        'senderName': 'CSKH VNB',
        'senderAvatar': 'https://via.placeholder.com/40',
      },
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.resources.colors;

    return Scaffold(
      backgroundColor: colors.backgroundColor,
      appBar: AppBar(
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundImage: const NetworkImage(
                'https://via.placeholder.com/32',
              ),
              backgroundColor: colors.themeColor.withOpacity(0.1),
            ),
            const SizedBox(width: 12),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'CSKH VNB',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                Text(
                  'Trực tuyến',
                  style: TextStyle(fontSize: 12, color: Colors.green),
                ),
              ],
            ),
          ],
        ),
        backgroundColor: colors.backgroundColor,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.call), onPressed: _makeCall),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: _showMoreOptions,
          ),
        ],
      ),
      body: Column(
        children: [
          // Chat messages
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                return _buildMessageBubble(_messages[index], colors);
              },
            ),
          ),

          // Typing indicator
          if (_isTyping)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundImage: const NetworkImage(
                      'https://via.placeholder.com/24',
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        _buildTypingDot(0),
                        _buildTypingDot(1),
                        _buildTypingDot(2),
                      ],
                    ),
                  ),
                ],
              ),
            ),

          // Message input
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 10,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.attach_file),
                  onPressed: _attachFile,
                ),
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: InputDecoration(
                      hintText: 'Nhập tin nhắn...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      filled: true,
                      fillColor: Colors.grey[100],
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    maxLines: null,
                    textInputAction: TextInputAction.send,
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.send),
                  onPressed: _sendMessage,
                  style: IconButton.styleFrom(
                    backgroundColor: colors.themeColor,
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMessageBubble(Map<String, dynamic> message, dynamic colors) {
    final isFromUser = message['isFromUser'];

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      child: Row(
        mainAxisAlignment:
            isFromUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isFromUser) ...[
            CircleAvatar(
              radius: 16,
              backgroundImage: message['senderAvatar'] != null
                  ? NetworkImage(message['senderAvatar'])
                  : null,
              backgroundColor: colors.themeColor.withOpacity(0.1),
              child: message['senderAvatar'] == null
                  ? Icon(Icons.person, size: 16, color: colors.themeColor)
                  : null,
            ),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: isFromUser ? colors.themeColor : Colors.grey[200],
                borderRadius: BorderRadius.circular(16).copyWith(
                  bottomLeft: isFromUser
                      ? const Radius.circular(16)
                      : const Radius.circular(4),
                  bottomRight: isFromUser
                      ? const Radius.circular(4)
                      : const Radius.circular(16),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    message['text'],
                    style: TextStyle(
                      color: isFromUser ? Colors.white : Colors.black87,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _formatTime(message['timestamp']),
                    style: TextStyle(
                      color: isFromUser ? Colors.white70 : Colors.grey[600],
                      fontSize: 11,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (isFromUser) ...[
            const SizedBox(width: 8),
            CircleAvatar(
              radius: 16,
              backgroundColor: colors.themeColor.withOpacity(0.1),
              child: Icon(Icons.person, size: 16, color: colors.themeColor),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildTypingDot(int index) {
    return AnimatedContainer(
      duration: Duration(milliseconds: 600 + (index * 200)),
      margin: const EdgeInsets.symmetric(horizontal: 2),
      width: 6,
      height: 6,
      decoration: const BoxDecoration(
        color: Colors.grey,
        shape: BoxShape.circle,
      ),
    );
  }

  String _formatTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inMinutes < 1) {
      return 'Vừa xong';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes} phút trước';
    } else if (difference.inHours < 24) {
      return '${difference.inHours} giờ trước';
    } else {
      return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
    }
  }

  void _sendMessage() {
    final text = _messageController.text.trim();
    if (text.isEmpty) return;

    // Add user message
    setState(() {
      _messages.add({
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'text': text,
        'isFromUser': true,
        'timestamp': DateTime.now(),
        'senderName': 'Bạn',
        'senderAvatar': null,
      });
    });

    _messageController.clear();
    _scrollToBottom();

    // Simulate typing
    setState(() {
      _isTyping = true;
    });

    // Simulate response after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      setState(() {
        _isTyping = false;
        _messages.add({
          'id': DateTime.now().millisecondsSinceEpoch.toString(),
          'text': _generateResponse(text),
          'isFromUser': false,
          'timestamp': DateTime.now(),
          'senderName': 'CSKH VNB',
          'senderAvatar': 'https://via.placeholder.com/40',
        });
      });
      _scrollToBottom();
    });
  }

  String _generateResponse(String userMessage) {
    final lowerMessage = userMessage.toLowerCase();

    if (lowerMessage.contains('vợt') || lowerMessage.contains('racket')) {
      return 'Chúng tôi có nhiều loại vợt cầu lông chất lượng cao từ các thương hiệu nổi tiếng như Yonex, Victor, Li-Ning. Bạn quan tâm đến loại vợt nào?';
    } else if (lowerMessage.contains('giá') || lowerMessage.contains('price')) {
      return 'Giá sản phẩm của chúng tôi rất cạnh tranh và thường xuyên có khuyến mãi. Bạn có thể xem chi tiết giá trên trang sản phẩm hoặc tôi có thể tư vấn cụ thể hơn.';
    } else if (lowerMessage.contains('giao hàng') ||
        lowerMessage.contains('shipping')) {
      return 'Chúng tôi giao hàng toàn quốc với thời gian 1-3 ngày làm việc. Phí vận chuyển từ 30.000đ - 50.000đ tùy khu vực.';
    } else if (lowerMessage.contains('đổi trả') ||
        lowerMessage.contains('return')) {
      return 'Chúng tôi chấp nhận đổi trả trong vòng 7 ngày kể từ ngày nhận hàng với điều kiện sản phẩm còn nguyên vẹn và có hóa đơn.';
    } else {
      return 'Cảm ơn bạn đã liên hệ! Tôi sẽ cố gắng hỗ trợ bạn tốt nhất. Bạn có cần tư vấn thêm về sản phẩm nào không?';
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  void _attachFile() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo),
                title: const Text('Chọn ảnh'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implement image picker
                },
              ),
              ListTile(
                leading: const Icon(Icons.camera_alt),
                title: const Text('Chụp ảnh'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implement camera
                },
              ),
              ListTile(
                leading: const Icon(Icons.file_copy),
                title: const Text('Chọn file'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implement file picker
                },
              ),
            ],
          ),
        );
      },
    );
  }

  void _makeCall() {
    // TODO: Implement call functionality
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Đang kết nối cuộc gọi...'),
        backgroundColor: Colors.green,
      ),
    );
  }

  void _showMoreOptions() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.history),
                title: const Text('Lịch sử chat'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Navigate to chat history
                },
              ),
              ListTile(
                leading: const Icon(Icons.block),
                title: const Text('Chặn tin nhắn'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implement block functionality
                },
              ),
              ListTile(
                leading: const Icon(Icons.report),
                title: const Text('Báo cáo'),
                onTap: () {
                  Navigator.pop(context);
                  // TODO: Implement report functionality
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
