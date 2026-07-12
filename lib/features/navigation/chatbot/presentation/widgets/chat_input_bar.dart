import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:file_picker/file_picker.dart';

class ChatInputBar extends StatefulWidget {
  final Function(String) onSend;
  final Function(File, String type)? onFileSend; // type: 'image' or 'pdf'

  const ChatInputBar({super.key, required this.onSend, this.onFileSend});

  @override
  State<ChatInputBar> createState() => _ChatInputBarState();
}

class _ChatInputBarState extends State<ChatInputBar> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();
  bool _hasText = false;
  bool _showEmojiPicker = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(() {
      setState(() => _hasText = _controller.text.trim().isNotEmpty);
    });
  }

  void _send() {
    if (_hasText) {
      widget.onSend(_controller.text);
      _controller.clear();
    }
  }

  void _toggleEmoji() {
    setState(() => _showEmojiPicker = !_showEmojiPicker);
    if (_showEmojiPicker) {
      _focusNode.unfocus();
    } else {
      _focusNode.requestFocus();
    }
  }

  void _insertEmoji(String emoji) {
    final text = _controller.text;
    final selection = _controller.selection;
    final newText = text.replaceRange(
      selection.start < 0 ? text.length : selection.start,
      selection.end < 0 ? text.length : selection.end,
      emoji,
    );
    _controller.value = TextEditingValue(
      text: newText,
      selection: TextSelection.collapsed(
        offset: (selection.start < 0 ? text.length : selection.start) + emoji.length,
      ),
    );
  }

  void _showAttachmentOptions() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 40, height: 4,
                decoration: BoxDecoration(color: const Color(0xFFEEEEEE), borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  _attachOption(
                    icon: Icons.photo_camera,
                    label: 'Camera',
                    color: const Color(0xFFF77062),
                    onTap: () async {
                      Navigator.pop(context);
                      final picker = ImagePicker();
                      final img = await picker.pickImage(source: ImageSource.camera, imageQuality: 80);
                      if (img != null && widget.onFileSend != null) {
                        widget.onFileSend!(File(img.path), 'image');
                      }
                    },
                  ),
                  _attachOption(
                    icon: Icons.photo_library,
                    label: 'Gallery',
                    color: const Color(0xFFFE5196),
                    onTap: () async {
                      Navigator.pop(context);
                      final picker = ImagePicker();
                      final img = await picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
                      if (img != null && widget.onFileSend != null) {
                        widget.onFileSend!(File(img.path), 'image');
                      }
                    },
                  ),
                  _attachOption(
                    icon: Icons.picture_as_pdf,
                    label: 'PDF',
                    color: const Color(0xFFFF6B6B),
                    onTap: () async {
                      Navigator.pop(context);
                      final result = await FilePicker.pickFiles(
                        type: FileType.custom,
                        allowedExtensions: ['pdf'],
                      );
                      if (result != null && result.files.single.path != null && widget.onFileSend != null) {
                        widget.onFileSend!(File(result.files.single.path!), 'pdf');
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: 10),
            ],
          ),
        ),
      ),
    );
  }

  Widget _attachOption({required IconData icon, required String label, required Color color, required VoidCallback onTap}) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        children: [
          Container(
            width: 60, height: 60,
            decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
            child: Icon(icon, color: color, size: 28),
          ),
          const SizedBox(height: 8),
          Text(label, style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  static const List<String> _emojis = [
    '😊','😂','❤️','👍','😍','🙏','😭','😘','🤔','😅',
    '🔥','✨','💯','🎉','😎','🥰','😢','😤','🤣','💪',
    '😇','🥳','😴','🤩','😋','👏','🌟','💫','🎊','🙌',
    '📚','🎧','🎓','💡','📖','🎵','🌙','☀️','🌈','⭐',
  ];

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Emoji Picker
        if (_showEmojiPicker)
          Container(
            height: 200,
            color: Colors.white,
            child: Column(
              children: [
                Container(height: 1, color: const Color(0xFFEEEEEE)),
                Expanded(
                  child: GridView.builder(
                    padding: const EdgeInsets.all(8),
                    gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 8,
                      childAspectRatio: 1,
                    ),
                    itemCount: _emojis.length,
                    itemBuilder: (context, index) {
                      return GestureDetector(
                        onTap: () => _insertEmoji(_emojis[index]),
                        child: Center(
                          child: Text(_emojis[index], style: const TextStyle(fontSize: 24)),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        // Input Bar
        Container(
          padding: EdgeInsets.only(
            left: 16, right: 16, top: 12,
            bottom: MediaQuery.of(context).padding.bottom + 12,
          ),
          decoration: const BoxDecoration(
            color: Colors.white,
            border: Border(top: BorderSide(color: Color(0xFFEEEEEE))),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: _controller,
                  focusNode: _focusNode,
                  maxLines: null,
                  minLines: 1,
                  maxLength: 1000,
                  buildCounter: (_, {required currentLength, required isFocused, maxLength}) => null,
                  keyboardType: TextInputType.multiline,
                  textInputAction: TextInputAction.newline,
                  onTap: () {
                    if (_showEmojiPicker) setState(() => _showEmojiPicker = false);
                  },
                  decoration: InputDecoration(
                    hintText: 'Write a message...',
                    hintStyle: const TextStyle(color: Color(0xFFBBBBBB), fontSize: 14),
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: Color(0xFFEEEEEE))),
                    enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: Color(0xFFEEEEEE))),
                    focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: Color(0xFFFE5196), width: 1.5)),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    suffixIcon: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: Icon(
                                _showEmojiPicker ? Icons.keyboard : Icons.emoji_emotions_outlined,
                                color: _showEmojiPicker ? const Color(0xFFFE5196) : const Color(0xFFBBBBBB),
                                size: 22,
                              ),
                              onPressed: _toggleEmoji,
                            ),
                            IconButton(
                              icon: const Icon(Icons.attach_file, color: Color(0xFFBBBBBB), size: 22),
                              onPressed: _showAttachmentOptions,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              GestureDetector(
                onTap: _send,
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 44, height: 44,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: _hasText ? const LinearGradient(colors: [Color(0xFFF77062), Color(0xFFFE5196)]) : null,
                    color: _hasText ? null : const Color(0xFFEEEEEE),
                  ),
                  child: Icon(Icons.send, color: _hasText ? Colors.white : const Color(0xFFBBBBBB), size: 20),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }
}
