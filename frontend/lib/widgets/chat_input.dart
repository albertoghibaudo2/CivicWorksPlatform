import 'package:flutter/material.dart';

import 'package:image_picker/image_picker.dart';
import '../models/milestone_model.dart';

class ChatInput extends StatefulWidget {
  final Function(String message, {String? attachmentType, XFile? file, Milestone? milestone}) onSend;
  final List<Milestone> milestones;

  const ChatInput({
    super.key,
    required this.onSend,
    this.milestones = const [],
  });

  @override
  State<ChatInput> createState() => _ChatInputState();
}

class _ChatInputState extends State<ChatInput> {
  final _msgCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();
  String? _selectedAttachment;
  String _attachmentType = "TEXT";
  XFile? _pickedFile;
  Milestone? _selectedMilestone;

  @override
  void dispose() {
    _msgCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 5,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          children: [
            if (widget.milestones.isNotEmpty) _buildMilestoneSelector(),
            if (_selectedAttachment != null)
              Container(
                margin: const EdgeInsets.only(bottom: 8),
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.indigo.shade50,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  children: [
                    Icon(_getIconForType(_attachmentType), color: Colors.indigo),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        "Adjuntar: $_attachmentType",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Colors.indigo,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, size: 20),
                      onPressed: () => setState(() {
                        _selectedAttachment = null;
                        _attachmentType = "TEXT";
                        _pickedFile = null;
                      }),
                    )
                  ],
                ),
              ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.add_circle, color: Colors.indigo, size: 28),
                  onPressed: () => _showMediaOptions(),
                ),
                Expanded(
                  child: TextField(
                    controller: _msgCtrl,
                    decoration: InputDecoration(
                      hintText: "Escribe un mensaje...",
                      filled: true,
                      fillColor: Colors.grey.shade100,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(24),
                        borderSide: BorderSide.none,
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                CircleAvatar(
                  backgroundColor: Colors.indigo,
                  child: IconButton(
                    icon: const Icon(Icons.send, color: Colors.white, size: 20),
                    onPressed: _handleSend,
                  ),
                )
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMilestoneSelector() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 4.0),
      child: DropdownButtonFormField<Milestone>(
        decoration: const InputDecoration(
          labelText: "Asociar a finalización de Hito (Opcional)",
          isDense: true,
        ),
        initialValue: _selectedMilestone,
        items: widget.milestones
            .where((m) => m.status != 'COMPLETED')
            .map((m) => DropdownMenuItem(value: m, child: Text(m.name)))
            .toList(),
        onChanged: (v) => setState(() => _selectedMilestone = v),
      ),
    );
  }

  void _showMediaOptions() {
    showModalBottomSheet(
      context: context,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        height: 250,
        child: GridView.count(
          crossAxisCount: 4,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          children: [
            _mediaOption(Icons.image, "Galería", Colors.purple, 'IMAGE'),
            _mediaOption(Icons.camera_alt, "Cámara", Colors.pink, 'IMAGE'),
            _mediaOption(Icons.videocam, "Video", Colors.orange, 'VIDEO'),
            _mediaOption(Icons.mic, "Audio", Colors.red, 'AUDIO'),
            _mediaOption(Icons.description, "Doc", Colors.blue, 'DOCUMENT'),
            _mediaOption(Icons.gif, "GIF", Colors.teal, 'GIF'),
          ],
        ),
      ),
    );
  }

  Widget _mediaOption(IconData icon, String label, Color color, String type) {
    return InkWell(
      onTap: () async {
        Navigator.pop(context);
        XFile? file;
        if (type == 'IMAGE') {
          file = await _picker.pickImage(source: ImageSource.gallery);
        } else if (type == 'VIDEO') {
          file = await _picker.pickVideo(source: ImageSource.gallery);
        }
        if (file != null) {
          setState(() {
            _attachmentType = type;
            _selectedAttachment = file!.name;
            _pickedFile = file;
          });
        }
      },
      child: Column(
        children: [
          CircleAvatar(
            radius: 25,
            backgroundColor: color.withValues(alpha: 0.1),
            child: Icon(icon, color: color),
          ),
          const SizedBox(height: 5),
          Text(label, style: const TextStyle(fontSize: 11))
        ],
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'DOCUMENT':
        return Icons.picture_as_pdf;
      case 'AUDIO':
        return Icons.mic;
      case 'VIDEO':
        return Icons.videocam;
      case 'GIF':
        return Icons.gif;
      default:
        return Icons.image;
    }
  }

  void _handleSend() {
    if (_msgCtrl.text.isEmpty && _selectedAttachment == null) return;

    widget.onSend(
      _msgCtrl.text,
      attachmentType: _attachmentType,
      file: _pickedFile,
      milestone: _selectedMilestone,
    );

    _msgCtrl.clear();
    setState(() {
      _selectedAttachment = null;
      _attachmentType = "TEXT";
      _pickedFile = null;
      _selectedMilestone = null;
    });
  }
}