import 'package:get/get.dart';
import 'package:demandium_provider/utils/core_export.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';

class BookingDetailsWidget extends StatelessWidget {
  final String? bookingId;
  final String? subBookingId;
  final bool isSubBooking;
  final TabController? tabController;
  const BookingDetailsWidget({
    super.key,
    this.bookingId,
    required this.isSubBooking,
    this.tabController,
    this.subBookingId,
  });
  @override
  Widget build(BuildContext context) {
    return GetBuilder<BookingDetailsController>(
      initState:
          (_) => Get.find<BookingDetailsController>().showHideExpandView(
            0,
            shouldUpdate: false,
          ),
      builder: (bookingDetailsController) {
        final bookingDetailsContent =
            isSubBooking
                ? bookingDetailsController.subBookingDetails
                : bookingDetailsController.bookingDetails;

        if (bookingDetailsContent == null &&
            bookingDetailsContent?.content == null) {
          return const Center(child: BookingDetailsShimmer());
        } else if (bookingDetailsContent != null &&
            bookingDetailsContent.content == null) {
          return SizedBox(
            height: Get.height * 0.7,
            child: BookingEmptyScreen(bookingId: bookingId ?? ""),
          );
        } else {
          final bookingDetails =
              isSubBooking
                  ? bookingDetailsController.subBookingDetails!.content
                  : bookingDetailsController.bookingDetails!.content;
          bool isPartial =
              (bookingDetails!.partialPayments != null &&
                      bookingDetails.partialPayments!.isNotEmpty)
                  ? true
                  : false;
          ConfigModel configModel = Get.find<SplashController>().configModel;
          String bookingStatus = bookingDetails.bookingStatus ?? "";
          int isGuest = bookingDetails.isGuest ?? 0;
          bool subBookingPaid = isSubBooking && bookingDetails.isPaid == 1;
          return Scaffold(
            body: Column(
              children: [
                Expanded(
                  child: RefreshIndicator(
                    onRefresh: () async {
                      if (isSubBooking) {
                        await Get.find<BookingDetailsController>()
                            .getBookingSubDetails(
                              subBookingId ?? "",
                              reload: false,
                            );
                      } else {
                        await Get.find<BookingDetailsController>()
                            .getBookingDetails(bookingId ?? "", reload: false);
                      }
                    },
                    child: SingleChildScrollView(
                      physics: const ClampingScrollPhysics(),
                      child: Column(
                        children: [
                          const SizedBox(height: Dimensions.paddingSizeDefault),
                          bookingDetails.bookingStatus != 'pending'
                              ? Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  const SizedBox(
                                    width: Dimensions.paddingSizeDefault,
                                  ),
                                  Expanded(
                                    child: CustomButton(
                                      btnTxt: "edit_booking".tr,
                                      icon: Icons.edit,
                                      onPressed:
                                          (!subBookingPaid &&
                                                  configModel
                                                          .content
                                                          ?.providerCanEditBooking ==
                                                      1 &&
                                                  !isPartial &&
                                                  (bookingStatus ==
                                                          "accepted" ||
                                                      bookingStatus ==
                                                          "ongoing") &&
                                                  (isGuest == 1 &&
                                                          bookingDetails
                                                                  .paymentMethod !=
                                                              "cash_after_service"
                                                      ? false
                                                      : true))
                                              ? () {
                                                Get.find<
                                                      BusinessSubscriptionController
                                                    >()
                                                    .openTrialEndBottomSheet()
                                                    .then((isTrail) {
                                                      if (isTrail) {
                                                        Get.to(
                                                          () => BookingEditScreen(
                                                            bookingEditType:
                                                                isSubBooking
                                                                    ? BookingEditType
                                                                        .subBooking
                                                                    : BookingEditType
                                                                        .regular,
                                                          ),
                                                        );
                                                      }
                                                    });
                                              }
                                              : null,
                                    ),
                                  ),

                                  const SizedBox(
                                    width: Dimensions.paddingSizeSmall,
                                  ),

                                  CustomButton(
                                    width: 120,
                                    color: Colors.blue,
                                    icon: Icons.file_present,
                                    btnTxt: "invoice".tr,
                                    onPressed: () async {
                                      showCustomDialog(
                                        child: const CustomLoader(),
                                      );
                                      String languageCode =
                                          Get.find<LocalizationController>()
                                              .locale
                                              .languageCode;
                                      String uri =
                                          "${AppConstants.baseUrl}${isSubBooking ? AppConstants.singleRepeatBookingInvoiceUrl : AppConstants.regularBookingInvoiceUrl}${bookingDetails.id}/$languageCode";
                                      if (kDebugMode) {
                                        print("Uri : $uri");
                                      }
                                      await _launchUrl(Uri.parse(uri));
                                      Get.back();
                                    },
                                  ),
                                  const SizedBox(
                                    width: Dimensions.paddingSizeDefault,
                                  ),
                                ],
                              )
                              : const SizedBox.shrink(),

                          const SizedBox(height: Dimensions.paddingSizeSmall),

                          BookingInformationView(
                            bookingDetails: bookingDetails,
                            isSubBooking: isSubBooking,
                          ),
                          if (!(bookingDetails
                                  ?.pickupInfo
                                  ?.pickupOption
                                  ?.isEmpty ??
                              true))
                            PickupDetailsCard(
                              laptopDetails:
                                  bookingDetails?.pickupInfo?.laptopDetails
                                      ?.toJson() ??
                                  {},
                              bookingOtp:
                                  bookingDetails?.pickupInfo?.bookingOtp,
                              status: bookingDetails?.pickupInfo?.pickupOption,
                              date: bookingDetails?.pickupInfo?.rescheduleDate,
                            ),
                          BookingSummeryView(bookingDetails: bookingDetails),

                          PaymentInfoView(bookingDetails: bookingDetails),

                          bookingDetails.bookingStatus == 'accepted' &&
                                  bookingDetails.serviceman == null
                              ? GetBuilder<ServicemanSetupController>(
                                builder: (servicemanSetupController) {
                                  return Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: Dimensions.paddingSizeLarge,
                                      vertical: Dimensions.paddingSizeSmall,
                                    ),
                                    child:
                                        !servicemanSetupController.isLoading
                                            ? CustomButton(
                                              btnTxt: "Assign_service_man".tr,
                                              onPressed:
                                                  () => bookingDetailsController
                                                      .showHideExpandView(350),
                                            )
                                            : CircularProgressIndicator(
                                              color:
                                                  Theme.of(context).hoverColor,
                                            ),
                                  );
                                },
                              )
                              : bookingDetails.bookingStatus != 'pending' &&
                                  bookingDetails.serviceman != null
                              ? BookingDetailsServicemanInfo(
                                bookingDetails: bookingDetails,
                              )
                              : const SizedBox.shrink(),

                          BookingDetailsCustomerInfo(
                            bookingDetails: bookingDetails,
                          ),

                          ServiceCompletedPhotoEvidence(
                            bookingDetails: bookingDetails,
                            isSubBooking: isSubBooking,
                          ),

                          const SizedBox(
                            height: Dimensions.paddingSizeExtraSmall,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                ((!isSubBooking ||
                            (isSubBooking &&
                                bookingDetails.bookingStatus != "pending")) &&
                        (bookingDetails.bookingStatus == "pending" ||
                            bookingDetails.bookingStatus == "accepted" ||
                            bookingDetails.bookingStatus == "ongoing"))
                    ? ChangeStatusDropdownButton(
                      bookingDetails: bookingDetails,
                      bookingId: bookingDetails.id!,
                      isSubBooking: isSubBooking,
                    )
                    : const SizedBox(),

                const SizedBox(height: Dimensions.paddingSizeDefault),
              ],
            ),

            floatingActionButton:
                bookingDetailsController.isShowChattingButton(
                      bookingDetails,
                      tabController,
                    )
                    ? Padding(
                      padding: EdgeInsets.only(
                        bottom: GetPlatform.isAndroid ? 70 : 35,
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          SizedBox(
                            height: 48,
                            width: 48,
                            child: FloatingActionButton(
                              shape: const CircleBorder(),

                              heroTag: "1",
                              elevation: 0.0,
                              backgroundColor: Colors.green,
                              onPressed:
                                  () async => await launchUrl(
                                    Uri(
                                      scheme: 'tel',
                                      path:
                                          bookingDetails
                                              .serviceAddress
                                              ?.contactPersonNumber ??
                                          bookingDetails
                                              .subBooking
                                              ?.serviceAddress
                                              ?.contactPersonNumber ??
                                          "",
                                    ),
                                    mode: LaunchMode.externalApplication,
                                  ),
                              child: Icon(
                                Icons.call,
                                color: light.cardColor,
                                size: 20,
                              ),
                            ),
                          ),

                          const SizedBox(
                            height: Dimensions.paddingSizeExtraSmall,
                          ),

                          SizedBox(
                            height: 48,
                            width: 48,
                            child: FloatingActionButton(
                              shape: const CircleBorder(),
                              heroTag: "2",
                              elevation: 0.0,
                              backgroundColor: Theme.of(context).primaryColor,
                              onPressed: () {
                                if (Get.find<UserProfileController>()
                                    .checkAvailableFeatureInSubscriptionPlan(
                                      featureType: "chat",
                                    )) {
                                  showCustomBottomSheet(
                                    child: CreateChannelDialog(
                                      isSubBooking: isSubBooking,
                                    ),
                                  );
                                }
                              },
                              child: Icon(
                                Icons.message_rounded,
                                color: light.cardColor,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )
                    : null,
          );
        }
      },
    );
  }

  Future<void> _launchUrl(Uri url) async {
    if (!await launchUrl(url)) {
      throw 'Could not launch $url';
    }
  }
}

class BookingEmptyScreen extends StatelessWidget {
  final String? bookingId;
  const BookingEmptyScreen({super.key, required this.bookingId});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Image.asset(
            Images.noResults,
            height: Get.height * 0.1,
            color: Theme.of(context).primaryColor,
          ),
          const SizedBox(height: Dimensions.paddingSizeLarge),
          Text("information_not_found".tr, style: robotoRegular),
          const SizedBox(height: Dimensions.paddingSizeLarge),

          CustomButton(
            height: 35,
            width: 120,
            radius: Dimensions.radiusExtraLarge,
            btnTxt: "go_back".tr,
            onPressed: () {
              Get.find<BookingRequestController>().removeBookingItemFromList(
                bookingId ?? "",
                shouldUpdate: true,
                bookingStatus: "",
              );
              Get.back();
            },
          ),
        ],
      ),
    );
  }
}

class PickupDetailsCard extends StatelessWidget {
  final Map<String, dynamic> laptopDetails;
  final dynamic bookingOtp;

  final dynamic status;

  final dynamic date;

  const PickupDetailsCard({
    super.key,
    required this.laptopDetails,
    this.bookingOtp,
    this.status,
    this.date,
  });

  @override
  Widget build(BuildContext context) {
    final List<String> imageUrls =
        (laptopDetails['images'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        [];

    return Card(
      elevation: 1,
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Pickup Details",
              style: robotoMedium.copyWith(
                fontSize: 16,
                color: Theme.of(context).primaryColor,
              ),
            ),
            const SizedBox(height: 8),
            _buildRow("Status", status?.toString()),
            const SizedBox(height: 8),
            if (status != null &&
                status.toString().toLowerCase() == "reschedule")
              _buildRow(
                "Date",
                date != null
                    ? DateFormat(
                      "yyyy-MM-dd HH:mm:ss",
                    ).format(DateTime.parse(date.toString()))
                    : "-",
              ),
            if (status != null && status.toString().toLowerCase() == "pickup")
              const SizedBox(height: 8),
            if (status != null && status.toString().toLowerCase() == "pickup")
              _buildRow("OTP", bookingOtp?.toString()),
            if (status != null && status.toString().toLowerCase() == "pickup")
              const SizedBox(height: 8),
            if (status != null && status.toString().toLowerCase() == "pickup")
              _buildRow("RAM", laptopDetails['ram']),
            if (status != null && status.toString().toLowerCase() == "pickup")
              const SizedBox(height: 8),
            if (status != null && status.toString().toLowerCase() == "pickup")
              _buildRow("Storage", laptopDetails['storage']),
            if (status != null && status.toString().toLowerCase() == "pickup")
              const SizedBox(height: 8),
            if (status != null && status.toString().toLowerCase() == "pickup")
              _buildRow("Processor", laptopDetails['processor']),
            if (status != null && status.toString().toLowerCase() == "pickup")
              const SizedBox(height: 8),
            if (status != null && status.toString().toLowerCase() == "pickup")
              _buildRow("Model", laptopDetails['model']),
            const SizedBox(height: 8),
            if (status != null && status.toString().toLowerCase() == "pickup")
              _buildRow("Note", laptopDetails['note']),
            if (status != null && status.toString().toLowerCase() == "pickup")
              const SizedBox(height: 12),
            if (imageUrls.isNotEmpty) _buildImageGrid(context, imageUrls),
          ],
        ),
      ),
    );
  }

  Widget _buildRow(String label, String? value) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: "$label: ",
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          TextSpan(
            text: value ?? "-",
            style: const TextStyle(
              fontWeight: FontWeight.normal,
              color: Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageGrid(BuildContext context, List<String> imageUrls) {
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 5,
        crossAxisSpacing: 5,
      ),
      itemCount: imageUrls.length,
      itemBuilder: (context, index) {
        final imageUrl = imageUrls[index];
        return GestureDetector(
          onTap: () => _showFullScreenImage(context, imageUrl),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: CachedNetworkImage(
              imageUrl: imageUrl,
              fit: BoxFit.cover,
              placeholder:
                  (context, url) => Container(
                    color: Colors.grey[200],
                    child: const Center(
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
              errorWidget:
                  (context, url, error) =>
                      const Icon(Icons.broken_image, color: Colors.grey),
            ),
          ),
        );
      },
    );
  }

  void _showFullScreenImage(BuildContext context, String imageUrl) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (_) => Scaffold(
              backgroundColor: Colors.black,
              body: GestureDetector(
                onTap: () => Navigator.pop(context),
                child: Center(child: CachedNetworkImage(imageUrl: imageUrl)),
              ),
            ),
      ),
    );
  }
}
