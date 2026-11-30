import 'package:flutter/material.dart';

class MessageBubble extends StatelessWidget {
  final String content;
  final String authorName;
  final DateTime timestamp;
  final String? attachmentUrl;
  final String? milestoneId;
  final String? changeRequestId;
  final bool isMe;
  final bool isProposal;
  final String? documentUrl;
  final String? userId;

  const MessageBubble({
    super.key,
    required this.content,
    required this.authorName,
    required this.timestamp,
    this.attachmentUrl,
    this.milestoneId,
    this.changeRequestId,
    required this.isMe,
    required this.isProposal,
    this.documentUrl,
    this.userId,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Column(
        crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
        children: [
          if (milestoneId != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: Colors.green, borderRadius: BorderRadius.circular(10)),
              child: const Text("✔ Hito Validado por Empresa", style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
            ),
          if (!isMe)
            Text(authorName, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
          if (isProposal)
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: Colors.grey.shade100, borderRadius: BorderRadius.circular(8)),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (documentUrl != null)
                    Container(
                      padding: const EdgeInsets.only(left: 12, top: 4),
                      child: InkWell(
                        onTap: () {},
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.attach_file, size: 14, color: Colors.green),
                            SizedBox(width: 4),
                            Text("Ver Documentación", style: TextStyle(fontSize: 11, color: Colors.green, decoration: TextDecoration.underline)),
                          ],
                        ),
                      ),
                    ),
                  const Divider(),
                  Text(content, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          if (changeRequestId != null)
            Container(
              padding: const EdgeInsets.all(8),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("Propuesta de Cambio de Proyecto", style: TextStyle(fontWeight: FontWeight.bold, color: Colors.deepOrange)),
                  SizedBox(height: 8),
                ],
              ),
            ),
        ],
      ),
    );
  }
}