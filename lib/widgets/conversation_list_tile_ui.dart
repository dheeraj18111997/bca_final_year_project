// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:flutter/material.dart';
//
// import '../models/messaging_objects.dart';
//
// class ConversationListTileUi extends StatefulWidget {
//   final Conversation? conversation;
//
//   const ConversationListTileUi({super.key, this.conversation});
//
//   @override
//   State<ConversationListTileUi> createState() => _ConversationListTileUiState();
// }
//
// class _ConversationListTileUiState extends State<ConversationListTileUi> {
//   Conversation? _conversation;
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     _conversation = widget.conversation;
//     getOtherContactProfileImage();
//   }
//
//   getOtherContactProfileImage() {
//     _conversation!.otherContact!.getContactInfoFromFirestore().whenComplete(() {
//       setState(() {});
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return ListTile(
//       leading: GestureDetector(
//         onTap: () {},
//         child: CircleAvatar(
//           backgroundImage: NetworkImage(_conversation!.otherContact!.imageUrl!),
//           radius: MediaQuery.of(context).size.width / 14.0,
//         ),
//       ),
//       title: Text(
//         _conversation!.otherContact!.getFullName(),
//         style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18.5),
//       ),
//       subtitle: AutoSizeText(
//         widget.conversation!.lastMessage!.text!,
//         minFontSize: 16,
//         overflow: TextOverflow.ellipsis,
//       ),
//       trailing: Text(
//         widget.conversation!.lastMessage!.getMessageDateTime(),
//         style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
//       ),
//       contentPadding: const EdgeInsets.fromLTRB(25, 15, 25, 15),
//     );
//   }
// }

import 'package:auto_size_text/auto_size_text.dart';
import 'package:flutter/material.dart';

import '../models/messaging_objects.dart';

class ConversationListTileUi extends StatefulWidget {
  final Conversation? conversation;

  const ConversationListTileUi({super.key, this.conversation});

  @override
  State<ConversationListTileUi> createState() => _ConversationListTileUiState();
}

class _ConversationListTileUiState extends State<ConversationListTileUi> {
  Conversation? _conversation;
  bool _isLoading = true; // Track loading state for profile image

  @override
  void initState() {
    super.initState();
    _conversation = widget.conversation;
    if (_conversation?.otherContact != null) {
      _loadOtherContactProfile();
    } else {
      _isLoading = false; // No contact to load, ready immediately
    }
  }

  Future<void> _loadOtherContactProfile() async {
    try {
      await _conversation!.otherContact!.getContactInfoFromFirestore();
    } catch (e) {
      debugPrint('Error loading contact info: $e');
      // Optionally handle error, e.g., set a default image URL
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final conversation = _conversation ?? widget.conversation;
    if (conversation == null) {
      // Fallback for null conversation: show a placeholder tile
      return ListTile(
        leading: const CircleAvatar(child: Icon(Icons.person, size: 32)),
        title: const Text('Loading conversation...'),
        subtitle: const Text(''),
        trailing: const Text(''),
        contentPadding: const EdgeInsets.fromLTRB(25, 15, 25, 15),
      );
    }

    final otherContact = conversation.otherContact;
    final lastMessage = conversation.lastMessage;
    final imageUrl = otherContact?.imageUrl;
    final fullName = otherContact?.getFullName() ?? 'Unknown Contact';
    final messageText = lastMessage?.text ?? '';
    final messageDate = lastMessage?.getMessageDateTime() ?? '';

    return ListTile(
      leading: GestureDetector(
        onTap: () {},
        child: CircleAvatar(
          backgroundImage:
              imageUrl != null && !_isLoading ? NetworkImage(imageUrl) : null,
          child:
              imageUrl == null || _isLoading
                  ? const Icon(Icons.person, size: 32)
                  : null,
          radius: MediaQuery.of(context).size.width / 14.0,
        ),
      ),
      title: Text(
        fullName,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18.5),
      ),
      subtitle: AutoSizeText(
        messageText.isEmpty ? 'No messages yet' : messageText,
        minFontSize: 16,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      trailing: Text(
        messageDate,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
      ),
      contentPadding: const EdgeInsets.fromLTRB(25, 15, 25, 15),
    );
  }
}
