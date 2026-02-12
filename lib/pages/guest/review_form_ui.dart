import 'package:bookmyhotel/common/common_functions.dart';
import 'package:custom_rating_bar/custom_rating_bar.dart';
import 'package:flutter/material.dart';

import '../../models/posting_objects.dart';
import '../../models/user_objects.dart';

class ReviewFormUi extends StatefulWidget {
  final Posting? posting;
  final UserModel? user;

  const ReviewFormUi({super.key, this.posting, this.user});

  @override
  State<ReviewFormUi> createState() => _ReviewFormUiState();
}

class _ReviewFormUiState extends State<ReviewFormUi> {
  TextEditingController _controller = new TextEditingController();
  double _rating = 2.0;

  _saveNewReview() {
    if (widget.posting == null) {
      widget.user!.postNewReview(_controller.text, _rating).whenComplete(() {
        _controller.text = "";
        _rating = 2.5;
        setState(() {});
        CommonFunctions.showSnackBar(context, "Your review has been submitted");
        Navigator.pop(context);
      });
    } else {
      widget.posting!.postNewReview(_controller.text, _rating).whenComplete(() {
        _controller.text = "";
        _rating = 2.5;
        setState(() {});
        CommonFunctions.showSnackBar(context, "Your review has been submitted");
        Navigator.pop(context);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: Colors.black, width: 2.0),
        borderRadius: BorderRadius.circular(10.0),
      ),
      child: Padding(
        padding: const EdgeInsets.all(15.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Form(
              child: Column(
                children: <Widget>[
                  TextFormField(
                    decoration: const InputDecoration(
                      hintText: 'write here...',
                    ),
                    maxLines: 1,
                    style: const TextStyle(fontSize: 16),
                    controller: _controller,
                    validator: (text) {
                      if (text!.isEmpty) {
                        return "Please enter some text";
                      }
                    },
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 20, bottom: 10),
                        child: RatingBar(
                          size: 30,
                          maxRating: 5,
                          initialRating: _rating,
                          filledIcon: Icons.star,
                          emptyIcon: Icons.star_border,
                          filledColor: Colors.green,
                          onRatingChanged: (rating) {
                            _rating = rating;
                            setState(() {});
                          },
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(top: 8.0),
                        child: MaterialButton(
                          onPressed: _saveNewReview,
                          color: Colors.black,
                          child: const Text(
                            "Submit",
                            style: TextStyle(color: Colors.white),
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
