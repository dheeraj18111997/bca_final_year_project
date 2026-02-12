import 'package:bookmyhotel/models/user_objects.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class Review {
  Contact? contact;
  String? text;
  double? rating;
  DateTime? dateTime;

  Review({this.contact, this.text, this.rating, this.dateTime});

  getReviewInfoFromFirestore(DocumentSnapshot snapshot) {
    rating = snapshot['rating'].toDouble() ?? 2.5;
    text = snapshot['text'] ?? "";

    Timestamp timestamp = snapshot['dateTime'] ?? Timestamp.now();
    dateTime = timestamp.toDate();

    String fullName = snapshot['name'] ?? "";
    String contactID = snapshot['userID'] ?? "";
    _loadContactInfo(contactID, fullName);
  }

  _loadContactInfo(String id, String fullName) {
    String firstName = "";
    String lastName = "";
    firstName = fullName.split(" ")[0];
    lastName = fullName.split(" ")[1];
    contact = Contact(id: id, firstName: firstName, lastName: lastName);
  }
}
