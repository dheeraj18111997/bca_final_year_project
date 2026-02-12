import 'dart:async';

import 'package:auto_size_text/auto_size_text.dart';
import 'package:bookmyhotel/common/common_functions.dart';
import 'package:bookmyhotel/constants/app_constants.dart';
import 'package:bookmyhotel/pages/guest/book_posting_page.dart';
import 'package:bookmyhotel/pages/guest/review_form_ui.dart';
import 'package:bookmyhotel/pages/host/view_profile_page.dart';
import 'package:bookmyhotel/widgets/posting_info_tile.dart';
import 'package:bookmyhotel/widgets/review_design_tile_ui.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import '../../models/posting_objects.dart';
import '../../models/review_objects.dart';

class ViewPostingPage extends StatefulWidget {
  static final String routeName = '/viewPostingRoute';
  final Posting? posting;

  const ViewPostingPage({super.key, this.posting});

  @override
  State<ViewPostingPage> createState() => _ViewPostingPageState();
}

class _ViewPostingPageState extends State<ViewPostingPage> {
  Posting? _posting;
  bool _isLoading = true;

  final Completer<GoogleMapController> _controller =
      Completer<GoogleMapController>();

  // static const CameraPosition _kGooglePlex = CameraPosition(
  //   target: LatLng(37.42796133580664, -122.085749655962),
  //   zoom: 14.4746,
  // );

  LatLng _propertyLatLong = LatLng(37.42796133580664, -122.085749655962);

  BitmapDescriptor? customIcon;

  bool _canSubmitReview = false;

  _checkIfUserCanReview() async {
    try {
      QuerySnapshot snapshots =
          await FirebaseFirestore.instance
              .collection('postings/${_posting!.id}/bookings')
              .where('userID', isEqualTo: AppConstants.currentUser.id)
              .get();

      _canSubmitReview = snapshots.docs.isNotEmpty;

      setState(() {});
    } catch (e) {
      print("Error checking review eligibility: $e");
      _canSubmitReview = false;
      setState(() {});
    }
  }

  setLatLngOfPropertyAddressForGoogleMap() async {
    final LatLng? position = await CommonFunctions.getLatLngFromAddress(
      _posting!.address.toString(),
    );

    _propertyLatLong = LatLng(position!.latitude, position.longitude);

    final GoogleMapController controller = await _controller.future;

    controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: _propertyLatLong, zoom: 15),
      ),
    );
    setState(() {});
  }

  loadCustomMarker() async {
    customIcon = await BitmapDescriptor.asset(
      const ImageConfiguration(size: Size(48, 48)),
      'assets/images/house.png',
    );
    setState(() {});
  }

  @override
  void initState() {
    super.initState();
    _posting = widget.posting;

    // Use Future.wait to load both async and set loading false only when both complete
    Future.wait<void>([
          // Explicit <void> type fixes the inference issue
          _posting!.getAllImagesFromStorage(),
          _posting!.getHostFromFirestore(),
          // setLatLngOfPropertyAddressForGoogleMap(),
          // loadCustomMarker(),
        ])
        .whenComplete(() {
          if (mounted) {
            // Check if widget is still mounted to avoid setState on unmounted widget
            setState(() {
              _isLoading = false;
            });
          }
        })
        .catchError((error) {
          // Optional: Handle errors (e.g., show a snackbar or log)
          if (mounted) {
            setState(() {
              _isLoading = false;
            });
            // Example: ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error loading data: $error')));
          }
        });
    setLatLngOfPropertyAddressForGoogleMap();
    loadCustomMarker();

    _checkIfUserCanReview();
  }

  // @override
  // void initState() {
  //   // TODO: implement initState
  //   super.initState();
  //   _posting = widget.posting;
  //   _posting!.getAllImagesFromStorage().whenComplete(() {
  //     setState(() {});
  //   });
  //   _posting!.getHostFromFirestore().whenComplete(() {
  //     setState(() {});
  //   });
  // }

  Widget _sectionCard({required String title, required Widget child}) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 20, color: Colors.white)),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.black,
        title: const Text(
          "Posting Details",
          style: TextStyle(color: Colors.white),
        ),
        actions: [
          !_isLoading && (_posting!.host!.id != AppConstants.currentUser.id)
              ? IconButton(
                icon: const Icon(Icons.favorite_border, color: Colors.white),
                onPressed: () {
                  AppConstants.currentUser.addSavedPosting(_posting!);

                  CommonFunctions.showSnackBar(
                    context,
                    "Added to your Favourite List",
                  );
                },
              )
              : Container(),
        ],
      ),
      body:
          _isLoading
              ? const Center(
                // Show loading indicator
                child: CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                ),
              )
              : SingleChildScrollView(
                padding: const EdgeInsets.only(bottom: 80),
                child: Column(
                  children: [
                    AspectRatio(
                      aspectRatio: 3 / 2,
                      child: PageView.builder(
                        itemCount: _posting!.displayImages!.length,
                        itemBuilder: (context, index) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(15),
                            child: Image(
                              image: _posting!.displayImages![index],
                              fit: BoxFit.cover,
                            ),
                          );
                        },
                      ),
                    ),

                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: AutoSizeText(
                        _posting!.name!,
                        textAlign: TextAlign.justify,
                        maxFontSize: 26,
                        minFontSize: 13,
                        maxLines: 3,
                      ),
                    ),

                    Container(
                      margin: const EdgeInsets.all(12),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[900],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        _posting!.description!,
                        style: const TextStyle(color: Colors.white70),
                        textAlign: TextAlign.justify,
                      ),
                    ),

                    _sectionCard(
                      title: "Details",
                      child: Column(
                        children: [
                          PostingInfoTile(
                            iconData: Icons.home,
                            category: _posting!.type!,
                            categoryInfo: '${_posting!.getNumGuests()} guests',
                          ),

                          PostingInfoTile(
                            iconData: Icons.hotel,
                            category: "Beds",
                            categoryInfo: _posting!.getBedroomText(),
                          ),

                          PostingInfoTile(
                            iconData: Icons.wc,
                            category: "Bathrooms",
                            categoryInfo: _posting!.getBathroomText(),
                          ),
                        ],
                      ),
                    ),

                    _sectionCard(
                      title: "Amenities",
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children:
                            _posting!.amenities!.map((amenity) {
                              return Chip(
                                label: Text(
                                  amenity,
                                  style: const TextStyle(color: Colors.white),
                                ),
                                backgroundColor: Colors.green.withValues(
                                  alpha: 0.2,
                                ),
                              );
                            }).toList(),
                      ),
                    ),

                    _sectionCard(
                      title: "Location",
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _posting!.getFullAddress(),
                            style: const TextStyle(color: Colors.white70),
                          ),
                          const SizedBox(height: 10),
                          //Google map
                          SizedBox(
                            height: 201,
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: GoogleMap(
                                mapType: MapType.hybrid,
                                initialCameraPosition: CameraPosition(
                                  target: _propertyLatLong,
                                  zoom: 15,
                                ),
                                markers: {
                                  Marker(
                                    markerId: const MarkerId("Home"),
                                    position: _propertyLatLong,
                                    icon:
                                        customIcon ??
                                        BitmapDescriptor.defaultMarker,
                                    infoWindow: InfoWindow(
                                      title: "Property",
                                      snippet: _posting!.address,
                                    ),
                                  ),
                                },
                                onMapCreated: (GoogleMapController controller) {
                                  _controller.complete(controller);
                                },
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    _sectionCard(
                      title: "Reviews",
                      child: Column(
                        children: [
                          _canSubmitReview
                              ? ReviewFormUi(posting: _posting)
                              : Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey[800],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Text(
                                  "You can submit a review only if you booked this posting",
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ),

                          const SizedBox(height: 10),

                          StreamBuilder(
                            stream:
                                FirebaseFirestore.instance
                                    .collection(
                                      'postings/${_posting!.id}/reviews',
                                    )
                                    .snapshots(),
                            builder: (context, snapshots) {
                              if (snapshots.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                  child: CircularProgressIndicator(),
                                );
                              }
                              return ListView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                itemCount: snapshots.data!.docs.length,
                                itemBuilder: (context, index) {
                                  Review currentReview = Review();
                                  currentReview.getReviewInfoFromFirestore(
                                    snapshots.data!.docs[index],
                                  );

                                  return ReviewDesignTileUi(
                                    review: currentReview,
                                  );
                                },
                              );
                            },
                          ),
                        ],
                      ),
                    ),

                    Container(
                      width: double.infinity,
                      margin: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[850],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: GestureDetector(
                        onTap: () {
                          if (_canSubmitReview) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (c) => ViewProfilePage(
                                      contact: _posting!.host!,
                                    ),
                              ),
                            );
                          }
                        },
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Text(
                              "Hosted by",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 12),
                            CircleAvatar(
                              radius: 35,
                              backgroundImage: NetworkImage(
                                _posting!.host!.imageUrl!,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(_posting!.host!.getFullName()),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
      bottomNavigationBar: SafeArea(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            color: Colors.grey[900],
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.4),
                blurRadius: 6,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.only(left: 8, right: 8, bottom: 20),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      "💲${_posting!.price}",
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const Text(
                      "/ night",
                      style: TextStyle(color: Colors.white70, fontSize: 14),
                    ),
                  ],
                ),
                //Book Now button is only visible for users who are Not the host
                (_posting!.host!.id != AppConstants.currentUser.id)
                    ? ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (c) => BookPostingPage(posting: _posting),
                          ),
                        );
                      },
                      child: const Text(
                        "Book Now",
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    )
                    : Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 24,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey,
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        "Can't book your own Post",
                        style: TextStyle(fontSize: 10, color: Colors.white70),
                      ),
                    ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
