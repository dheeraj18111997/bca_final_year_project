// import 'package:auto_size_text/auto_size_text.dart';
// import 'package:custom_rating_bar/custom_rating_bar.dart';
// import 'package:flutter/material.dart';
//
// import '../models/review_objects.dart';
//
// class ReviewDesignTileUi extends StatefulWidget {
//   final Review? review;
//
//   const ReviewDesignTileUi({super.key, this.review});
//
//   @override
//   State<ReviewDesignTileUi> createState() => _ReviewDesignTileUiState();
// }
//
// class _ReviewDesignTileUiState extends State<ReviewDesignTileUi> {
//   Review? _review;
//   bool _isExpanded = false;
//
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     getReview();
//   }
//
//   getReview() {
//     _review = widget.review;
//     _review!.contact!.getContactInfoFromFirestore().whenComplete(() {
//       setState(() {});
//     });
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Row(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: <Widget>[
//         InkResponse(
//           onTap: () {},
//           child: CircleAvatar(
//             backgroundImage: NetworkImage(_review!.contact!.imageUrl!),
//             radius: MediaQuery.of(context).size.width / 15,
//           ),
//         ),
//         const SizedBox(width: 8),
//
//         Expanded(
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               AutoSizeText(
//                 _review!.contact!.getFullName(),
//                 style: const TextStyle(
//                   fontWeight: FontWeight.bold,
//                   fontSize: 16.0,
//                 ),
//               ),
//               RatingBar.readOnly(
//                 size: 30.0,
//                 maxRating: 5,
//                 initialRating: _review!.rating!,
//                 filledIcon: Icons.star,
//                 emptyIcon: Icons.star_border,
//                 filledColor: Colors.green,
//               ),
//               LayoutBuilder(
//                 builder: (context, constraints) {
//                   final text = _review!.text!;
//                   final textSpan = TextSpan(text: text);
//                   final textPainter = TextPainter(
//                     text: textSpan,
//                     maxLines: _isExpanded ? null : 2,
//                     textDirection: TextDirection.ltr,
//                   )..layout(maxWidth: constraints.maxWidth);
//                   final isOverflowing = textPainter.didExceedMaxLines;
//                   return Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         text,
//                         maxLines: _isExpanded ? null : 2,
//                         overflow:
//                             _isExpanded
//                                 ? TextOverflow.visible
//                                 : TextOverflow.ellipsis,
//                         style: const TextStyle(color: Colors.white70),
//                       ),
//                       if (isOverflowing)
//                         GestureDetector(
//                           onTap: () {
//                             setState(() {
//                               _isExpanded = !_isExpanded;
//                             });
//                           },
//                           child: Text(
//                             _isExpanded ? 'See less' : 'See more',
//                             style: const TextStyle(
//                               color: Colors.blueAccent,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                     ],
//                   );
//                 },
//               ),
//             ],
//           ),
//         ),
//       ],
//     );
//   }
// }

import 'package:auto_size_text/auto_size_text.dart';
import 'package:custom_rating_bar/custom_rating_bar.dart';
import 'package:flutter/material.dart';

import '../models/review_objects.dart';

class ReviewDesignTileUi extends StatefulWidget {
  final Review? review;

  const ReviewDesignTileUi({super.key, this.review});

  @override
  State<ReviewDesignTileUi> createState() => _ReviewDesignTileUiState();
}

class _ReviewDesignTileUiState extends State<ReviewDesignTileUi> {
  Review? _review;
  bool _isExpanded = false;
  bool _isLoading = true; // Track loading state for contact info

  @override
  void initState() {
    super.initState();
    getReview();
  }

  void getReview() {
    if (widget.review == null) {
      _isLoading = false; // No review, no loading
      setState(() {});
      return;
    }

    _review = widget.review;
    final contact = _review?.contact;
    if (contact == null) {
      _isLoading = false;
      setState(() {});
      return;
    }

    // Async load contact info
    contact.getContactInfoFromFirestore().whenComplete(() {
      if (mounted) {
        // Ensure widget is still mounted
        setState(() {
          _isLoading = false;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_review == null) {
      return const SizedBox.shrink(); // Or a placeholder widget if preferred
    }

    final contact = _review!.contact;
    if (contact == null) {
      return const SizedBox.shrink(); // Handle missing contact
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        InkResponse(
          onTap: () {}, // Add your onTap logic here if needed
          child:
              _isLoading
                  ? const CircularProgressIndicator(
                    strokeWidth: 2,
                  ) // Tiny loader for avatar
                  : CircleAvatar(
                    backgroundImage:
                        contact.imageUrl != null
                            ? NetworkImage(
                              contact.imageUrl!,
                            ) // Safe unwrap after null check
                            : null, // Falls back to default avatar (e.g., initials)
                    radius: MediaQuery.of(context).size.width / 15,
                    backgroundColor: Colors.grey[300], // Placeholder color
                  ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Name with null check
              AutoSizeText(
                contact.getFullName() ?? 'Unknown User', // Fallback text
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16.0,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              // Rating with null check
              if (_review!.rating != null)
                RatingBar.readOnly(
                  size: 30.0,
                  maxRating: 5,
                  initialRating: _review!.rating!,
                  filledIcon: Icons.star,
                  emptyIcon: Icons.star_border,
                  filledColor: Colors.green,
                )
              else
                const Text('No rating', style: TextStyle(color: Colors.grey)),
              // Text with expansion
              if (!_isLoading) // Only show text after loading
                LayoutBuilder(
                  builder: (context, constraints) {
                    final text = _review!.text ?? ''; // Null fallback
                    if (text.isEmpty) {
                      return const SizedBox.shrink();
                    }
                    final textSpan = TextSpan(text: text);
                    final textPainter = TextPainter(
                      text: textSpan,
                      maxLines: 2,
                      textDirection: TextDirection.ltr,
                    )..layout(maxWidth: constraints.maxWidth);
                    final isOverflowing = textPainter.didExceedMaxLines;
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AnimatedSize(
                          duration: const Duration(milliseconds: 200),
                          child: ConstrainedBox(
                            constraints:
                                _isExpanded
                                    ? const BoxConstraints()
                                    : BoxConstraints(
                                      maxHeight:
                                          textPainter.preferredLineHeight * 2,
                                    ),
                            child: Text(
                              text,
                              maxLines: _isExpanded ? null : 2,
                              overflow:
                                  _isExpanded
                                      ? TextOverflow.visible
                                      : TextOverflow.ellipsis,
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ),
                        ),
                        if (isOverflowing)
                          GestureDetector(
                            onTap: () {
                              setState(() {
                                _isExpanded = !_isExpanded;
                              });
                            },
                            child: Text(
                              _isExpanded ? 'See less' : 'See more',
                              style: const TextStyle(
                                color: Colors.blueAccent,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                )
              else
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8.0),
                  child: LinearProgressIndicator(), // Or shimmer for text area
                ),
            ],
          ),
        ),
      ],
    );
  }
}
