import 'dart:convert';
import 'dart:io';

import 'package:bookmyhotel/constants/app_constants.dart';
import 'package:bookmyhotel/models/messaging_objects.dart';
import 'package:bookmyhotel/models/posting_objects.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import 'package:http/http.dart' as http;

class Contact {
  String? id;
  String? firstName;
  String? lastName;
  String? fullName;
  MemoryImage? displayImage;
  String? imageUrl;

  Contact({
    this.id = "",
    this.firstName = "",
    this.lastName = "",
    this.fullName = "",
    this.displayImage,
    this.imageUrl,
  });

  String getFullName() {
    return fullName = firstName! + " " + lastName!;
  }

  getContactInfoFromFirestore() async {
    DocumentSnapshot snapshot =
        await FirebaseFirestore.instance.collection('users').doc(id).get();
    firstName = snapshot['firstName'] ?? "";
    lastName = snapshot['lastName'] ?? "";
    imageUrl =
        snapshot['imageUrl'] ??
        "https://cdn-icons-png.flaticon.com/512/3135/3135715.png";
  }

  UserModel createUserFromContact() {
    return UserModel(
      id: id!,
      firstName: firstName!,
      lastName: lastName!,
      imageUrl: imageUrl!,
    );
  }
}

class UserModel extends Contact {
  DocumentSnapshot? snapshot;
  String? email;
  String? bio;
  String? city;
  String? country;
  bool? isHost;
  bool? isCurrentlyHosting;
  String? password;
  String? imageUrl;

  List<Booking>? bookings;

  List<Posting>? savedPostings;

  List<Posting>? myPostings;

  UserModel({
    String id = "",
    String firstName = "",
    String lastName = "",
    MemoryImage? displayImage,
    this.email = "",
    this.bio = "",
    this.city = "",
    this.country = "",
    this.imageUrl,
  }) : super(
         id: id,
         firstName: firstName,
         lastName: lastName,
         displayImage: displayImage,
       ) {
    isHost = false;
    isCurrentlyHosting = false;

    savedPostings = [];

    bookings = [];

    myPostings = [];
  }

  addUserToFirestore() async {
    Map<String, dynamic> data = {
      "bio": bio,
      "city": city,
      "country": country,
      "email": email,
      "firstName": firstName,
      "isHost": false,
      "lastName": lastName,
      "myPostingIDs": [],
      "savePostingIds": [],
      "earnings": 0,
      "imageUrl": imageUrl,
    };
    await FirebaseFirestore.instance.doc('users/$id').set(data);
  }

  addImageToFirestore(File imageFile) async {
    String? imageUrl;
    final url = Uri.parse('https://api.cloudinary.com/v1_1/dkrpsz5k7/upload');
    final request =
        http.MultipartRequest('POST', url)
          ..fields['upload_preset'] = 'dheeraj'
          ..files.add(
            await http.MultipartFile.fromPath('file', imageFile!.path),
          );
    final response = await request.send();
    if (response.statusCode == 200) {
      final responseData = await response.stream.toBytes();
      final responseString = String.fromCharCodes(responseData);
      final jsonMap = jsonDecode(responseString);
      final url = jsonMap['url'];
      imageUrl = url;
    }
    return imageUrl;
  }

  getPersonalInfoFromFirestore() async {
    await getUserInfoFromFirestore();
    await getMyPostingsFromFirestore();
    await getAllBookingsFromFirestore();
    await getSavedPostingsFromFirestore();
  }

  getAllBookingsFromFirestore() async {
    bookings = [];
    QuerySnapshot snapshots =
        await FirebaseFirestore.instance.collection('users/$id/bookings').get();
    for (var snapshot in snapshots.docs) {
      Booking userBooking = Booking();
      await userBooking.getBookingInfoFromFirestoreFromUser(
        createContactFromUser(),
        snapshot,
      );
      bookings!.add(userBooking);
    }
  }

  getUserInfoFromFirestore() async {
    DocumentSnapshot snapshot =
        await FirebaseFirestore.instance.collection('users').doc(id).get();
    this.snapshot = snapshot;
    firstName = snapshot['firstName'] ?? "";
    lastName = snapshot['lastName'] ?? "";
    email = snapshot['email'] ?? "";
    bio = snapshot['bio'] ?? "";
    city = snapshot['city'] ?? "";
    country = snapshot['country'] ?? "";
    isHost = snapshot['isHost'] ?? false;
    imageUrl =
        snapshot['imageUrl'] ??
        "https://cdn-icons-png.flaticon.com/512/3135/3135715.png";
  }

  getMyPostingsFromFirestore() async {
    List<String> myPostingIDs =
        List<String>.from(snapshot!['myPostingIDs']) ?? [];
    for (String postingID in myPostingIDs) {
      Posting eachPost = Posting(id: postingID);
      await eachPost.getPostingInfoFromFirestore();
      await eachPost.getAllBookingsFromFirestore();
      await eachPost.getAllImagesFromStorage();
      myPostings!.add(eachPost);
    }
  }

  becomeHost() async {
    isHost = true;
    Map<String, dynamic> data = {'isHost': true};
    await FirebaseFirestore.instance.doc('users/$id').update(data);
    changeCurrentlyHosting(true);
  }

  changeCurrentlyHosting(bool isHosting) {
    isCurrentlyHosting = isHosting;
  }

  Contact createContactFromUser() {
    return Contact(
      id: id,
      firstName: firstName,
      lastName: lastName,
      displayImage: displayImage,
    );
  }

  addPostingToMyPostings(Posting posting) async {
    myPostings!.add(posting);

    List<String> myPostingIDs = [];
    myPostings!.forEach((posting) {
      myPostingIDs.add(posting.id!);
    });

    await FirebaseFirestore.instance.doc('users/$id').update({
      'myPostingIDs': myPostingIDs,
    });
  }

  addBookingToFirestore(
    Booking booking,
    int totalPriceForAllNights,
    hostID,
  ) async {
    //add booking to current user[guest] record
    Map<String, dynamic> data = {
      'dates': booking.dates,
      'postingID': booking.posting!.id!,
    };
    await FirebaseFirestore.instance
        .doc('users/$id/bookings/${booking.id}')
        .set(data);

    //update host earnings
    String earningsOld = "";
    await FirebaseFirestore.instance.collection("users").doc(hostID).get().then(
      (dataSnap) {
        earningsOld = dataSnap["earnings"].toString();
      },
    );
    await FirebaseFirestore.instance.collection("users").doc(hostID).update({
      "earnings": totalPriceForAllNights + int.parse(earningsOld),
    });
    bookings!.add(booking);
    await initNewBookingConversation(booking);
  }

  initNewBookingConversation(Booking booking) async {
    Conversation conversation = Conversation();
    await conversation.addConversationToFirestore(booking.posting!.host!);

    String text = "[New Booking] hello, send message here.";
    await conversation.addMessageToFirestore(text);
  }

  List<Booking> getUpcomingTrips() {
    List<Booking> upcomingTrips = [];

    bookings!.forEach((booking) {
      if (booking.dates!.last.compareTo(DateTime.now()) > 0) {
        upcomingTrips.add(booking);
      }
    });
    return upcomingTrips;
  }

  List<Booking> getPreviousTrips() {
    List<Booking> previousTrips = [];
    bookings!.forEach((booking) {
      if (booking.dates!.last.compareTo(DateTime.now()) <= 0) {
        previousTrips.add(booking);
      }
    });
    return previousTrips;
  }

  List<DateTime> getAllBookedDates() {
    List<DateTime> allBookedDates = [];

    myPostings!.forEach((posting) {
      posting.bookings!.forEach((booking) {
        allBookedDates.addAll(booking.dates!);
      });
    });
    return allBookedDates;
  }

  addSavedPosting(Posting posting) async {
    for (var savedPosting in savedPostings!) {
      if (savedPosting.id == posting.id) {
        return;
      }
    }
    savedPostings!.add(posting);

    List<String> savedPostingIDs = [];

    savedPostings!.forEach((savedPosting) {
      savedPostingIDs.add(savedPosting.id!);
    });
    await FirebaseFirestore.instance.doc('users/$id').update({
      'savePostingIds': savedPostingIDs,
    });
  }

  removeSavedPosting(Posting posting) async {
    for (int i = 0; i < savedPostings!.length; i++) {
      if (savedPostings![i].id == posting.id) {
        savedPostings!.removeAt(i);
        break;
      }
    }
    List<String> savedPostingIDs = [];
    savedPostings!.forEach((savedPosting) {
      savedPostingIDs.add(savedPosting.id!);
    });
    await FirebaseFirestore.instance.doc('users/$id').update({
      'savePostingIds': savedPostingIDs,
    });
  }

  getSavedPostingsFromFirestore() async {
    List<String> savedPostingIDs =
        List<String>.from(snapshot!['savePostingIds']) ?? [];
    for (String postingID in savedPostingIDs) {
      Posting newPosting = Posting(id: postingID);
      await newPosting.getPostingInfoFromFirestore();
      await newPosting.getFirstImageFromStorage();
      savedPostings!.add(newPosting);
    }
  }

  postNewReview(String text, double rating) async {
    Map<String, dynamic> data = {
      'dateTime': DateTime.now(),
      'name': AppConstants.currentUser!.getFullName(),
      'rating': rating,
      'text': text,
      'userID': AppConstants.currentUser!.id,
    };
    await FirebaseFirestore.instance.collection('users/$id/reviews').add(data);
  }

  updateUserInFirestore() async {
    Map<String, dynamic> userDataMap = {
      "bio": bio,
      "city": city,
      "country": country,
      "firstName": firstName,
      "lastName": lastName,
      "imageUrl": imageUrl,
    };
    await FirebaseFirestore.instance.doc('users/$id').update(userDataMap);
  }
}
