import 'package:demandium_provider/feature/booking_details/widget/timeline/connectors.dart';
import 'package:demandium_provider/feature/booking_details/widget/timeline/indicator_theme.dart';
import 'package:demandium_provider/feature/booking_details/widget/timeline/indicators.dart';
import 'package:demandium_provider/feature/booking_details/widget/timeline/timeline_theme.dart';
import 'package:demandium_provider/feature/booking_details/widget/timeline/timeline_tile_builder.dart';
import 'package:demandium_provider/feature/booking_details/widget/timeline/timelines.dart';
import 'package:get/get.dart';
import 'package:demandium_provider/utils/core_export.dart';

class BookingStatus extends StatefulWidget {
  final String? bookingId;
  final bool isSubBooking;
  const BookingStatus({super.key, this.bookingId, required this.isSubBooking});

  @override
  State<BookingStatus> createState() => _BookingStatusState();
}

class _BookingStatusState extends State<BookingStatus> {
  @override
  void initState() {
    super.initState();
    Get.find<BookingDetailsController>().updateServicePageCurrentState(
      BookingDetailsTabControllerState.status,
      shouldUpdate: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return GetBuilder<BookingDetailsController>(
      builder: (bookingDetailsController) {
        final bookingDetailsContent =
            widget.isSubBooking
                ? bookingDetailsController.subBookingDetails
                : bookingDetailsController.bookingDetails;

        if (bookingDetailsContent == null &&
            bookingDetailsContent?.content == null) {
          return const Center(child: BookingDetailsShimmer());
        } else if (bookingDetailsController.bookingDetails != null &&
            bookingDetailsController.bookingDetails!.content == null) {
          return SizedBox(
            height: Get.height * 0.7,
            child: BookingEmptyScreen(bookingId: widget.bookingId),
          );
        } else {
          final bookingDetails =
              widget.isSubBooking
                  ? bookingDetailsController.subBookingDetails!.content!
                  : bookingDetailsController.bookingDetails!.content!;
          return Padding(
            padding: const EdgeInsets.all(Dimensions.paddingSizeDefault),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${'booking_date'.tr} : ',
                      style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                      ),
                    ),
                    Text(
                      DateConverter.dateMonthYearTime(
                        DateConverter.isoUtcStringToLocalDate(
                          bookingDetails.createdAt!,
                        ),
                      ),
                      style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                      ),
                      textDirection: TextDirection.ltr,
                    ),
                  ],
                ),

                const SizedBox(height: Dimensions.paddingSizeDefault),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      '${'scheduled_date'.tr} : ',
                      style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                      ),
                    ),

                    if (bookingDetails.serviceSchedule != null)
                      Text(
                        DateConverter.dateMonthYearTime(
                          DateTime.tryParse(bookingDetails.serviceSchedule!),
                        ),
                        style: robotoRegular.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                        ),
                        textDirection: TextDirection.ltr,
                      ),
                  ],
                ),

                const SizedBox(height: Dimensions.paddingSizeDefault),
                RichText(
                  text: TextSpan(
                    text: '${'payment_status'.tr}:   ',
                    style: robotoMedium.copyWith(
                      fontSize: Dimensions.fontSizeDefault,
                      color: Theme.of(context).textTheme.bodyLarge!.color,
                    ),
                    children: [
                      TextSpan(
                        text:
                            bookingDetails.isPaid == 1
                                ? 'paid'.tr
                                : 'unpaid'.tr,
                        style: robotoMedium.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          color:
                              bookingDetails.isPaid == 0
                                  ? Theme.of(context).colorScheme.error
                                  : Colors.green,
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: Dimensions.paddingSizeDefault),
                RichText(
                  text: TextSpan(
                    text: '${'Booking_Status'.tr}:   ',
                    style: robotoMedium.copyWith(
                      fontSize: Dimensions.fontSizeDefault,
                      color: Theme.of(context).textTheme.bodyLarge!.color,
                    ),
                    children: [
                      TextSpan(
                        text: bookingDetails.bookingStatus!.tr,
                        style: robotoMedium.copyWith(
                          fontSize: Dimensions.fontSizeDefault,
                          color:
                              ColorResources.buttonTextColorMap[bookingDetails
                                  .bookingStatus],
                          decoration: TextDecoration.none,
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: Dimensions.paddingSizeDefault),

                Timeline1(
                  bookingDetails: bookingDetails,
                  statusHistories: bookingDetails.statusHistories,
                  scheduleHistories: bookingDetails.scheduleHistories,
                  increment:
                      bookingDetails.scheduleHistories!.length > 1 &&
                              bookingDetails.statusHistories!.isNotEmpty
                          ? 2
                          : 1,
                ),

                const SizedBox(height: Dimensions.paddingSizeExtraLarge),
              ],
            ),
          );
        }
      },
    );
  }
}

class Timeline1 extends StatelessWidget {
  final BookingDetailsContent? bookingDetails;
  final List<StatusHistories>? statusHistories;
  final List<ScheduleHistories>? scheduleHistories;
  final int increment;
  const Timeline1({
    super.key,
    required this.statusHistories,
    this.scheduleHistories,
    required this.increment,
    this.bookingDetails,
  });

  @override
  Widget build(BuildContext context) {
    // Prepare your lists
    final List<StatusHistories> statusList = statusHistories ?? [];
    final List<ScheduleHistories> scheduleList = scheduleHistories ?? [];
    final List<Refund> refundList = List<Refund>.from(
      bookingDetails?.refunds ?? [],
    );

    // Build a flat timeline event list
    final List<Map<String, dynamic>> timelineEvents = [];

    // 0. Customer booked the service
    timelineEvents.add({'type': 'booking'});

    // 1. Status histories
    for (final status in statusList) {
      timelineEvents.add({'type': 'status', 'data': status});
    }

    // 2. Schedule histories (skip first if you want)
    for (int i = 1; i < scheduleList.length; i++) {
      timelineEvents.add({'type': 'schedule', 'data': scheduleList[i]});
    }

    // 3. Refunds
    refundList.sort((a, b) {
      DateTime dateA =
          a.createdAt is String
              ? DateConverter.isoUtcStringToLocalDate(a.createdAt as String)
              : a.createdAt;
      DateTime dateB =
          b.createdAt is String
              ? DateConverter.isoUtcStringToLocalDate(b.createdAt as String)
              : b.createdAt;
      return dateA.compareTo(dateB); // ascending: oldest first
    });
    for (final refund in refundList) {
      timelineEvents.add({'type': 'refund', 'data': refund});
    }

    return Timeline.tileBuilder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      theme: TimelineThemeData(
        nodePosition: 0,
        indicatorTheme: const IndicatorThemeData(position: 0, size: 30.0),
      ),
      padding: EdgeInsets.symmetric(
        vertical: 20.0,
        horizontal: Get.find<LocalizationController>().isLtr ? 0 : 10,
      ),
      builder: TimelineTileBuilder.connected(
        connectionDirection: ConnectionDirection.before,
        itemCount: timelineEvents.length,
        contentsBuilder: (_, index) {
          final event = timelineEvents[index];
          switch (event['type']) {
            case 'booking':
              final createdAt =
                  scheduleHistories?.isNotEmpty == true
                      ? DateConverter.isoUtcStringToLocalDate(
                        scheduleHistories![0].createdAt!,
                      )
                      : DateTime.now();
              return _buildTimelineTile(
                context,
                title:
                    "${'service_booked_by_customer'.tr} ${bookingDetails?.customer?.firstName ?? bookingDetails?.serviceAddress?.contactPersonName ?? ""} ${bookingDetails?.customer?.lastName ?? ""}",
                date: createdAt,
              );
            case 'status':
              final status = event['data'] as StatusHistories;
              final userType = status.user?.userType?.tr ?? '';
              final userName =
                  "${status.user?.firstName ?? ""} ${status.user?.lastName ?? ""}";
              final date = DateConverter.isoUtcStringToLocalDate(
                status.createdAt!,
              );
              return _buildTimelineTile(
                context,
                title:
                    "${'booking'.tr} ${(status.bookingStatus ?? '').toLowerCase().tr} ${'by'.tr} $userType",
                subtitle: userName,
                date: date,
              );
            case 'schedule':
              final schedule = event['data'] as ScheduleHistories;
              final userType = schedule.user?.userType?.tr ?? '';
              final userName =
                  schedule.user?.userType != 'provider-admin'
                      ? "${schedule.user?.firstName ?? ""} ${schedule.user?.lastName ?? ""}"
                      : bookingDetails?.provider?.companyName ?? '';
              final date =
                  DateTime.tryParse(schedule.schedule ?? '') ?? DateTime.now();
              return _buildTimelineTile(
                context,
                title: "${'schedule_changed_by'.tr} $userType",
                subtitle: userName,
                date: date,
              );
            case 'refund':
              final refund = event['data'] as Refund;
              DateTime? refundDate;
              if (refund.createdAt is String) {
                refundDate = DateConverter.isoUtcStringToLocalDate(
                  refund.createdAt as String,
                );
              } else
                refundDate = (refund.createdAt as DateTime).toLocal();

              return Padding(
                padding: const EdgeInsets.only(
                  left: 20.0,
                  bottom: 20.0,
                  top: 7,
                  right: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "${'Refund '.tr}: ${refund.refundStatus.tr}",
                      style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeDefault,
                      ),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    Text(
                      "${'Refund Amount'.tr}: ${refund.refundAmount}",
                      style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                      ),
                    ),
                    const SizedBox(height: Dimensions.paddingSizeSmall),
                    Text(
                      refundDate != null
                          ? DateConverter.dateMonthYearTime(refundDate)
                          : 'No date',
                      style: robotoRegular.copyWith(
                        fontSize: Dimensions.fontSizeSmall,
                        color: Theme.of(context).secondaryHeaderColor,
                      ),
                      textDirection: TextDirection.ltr,
                    ),
                    const SizedBox(height: Dimensions.paddingSizeDefault),
                  ],
                ),
              );
            default:
              return const SizedBox();
          }
        },
        connectorBuilder:
            (_, __, ___) =>
                SolidLineConnector(color: Theme.of(context).primaryColor),
        indicatorBuilder:
            (_, __) => DotIndicator(
              color: Theme.of(context).primaryColor,
              child: Center(child: Icon(Icons.check, color: light.cardColor)),
            ),
      ),
    );
  }

  Widget _buildTimelineTile(
    BuildContext context, {
    required String title,
    String? subtitle,
    required DateTime date,
  }) {
    return Padding(
      padding: const EdgeInsets.only(
        left: 20.0,
        bottom: 20.0,
        top: 7,
        right: 10,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: robotoRegular.copyWith(fontSize: Dimensions.fontSizeDefault),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: Dimensions.paddingSizeSmall),
            Text(
              subtitle,
              style: robotoRegular.copyWith(
                fontSize: Dimensions.fontSizeSmall,
                color: Theme.of(context).secondaryHeaderColor,
              ),
            ),
          ],
          const SizedBox(height: Dimensions.paddingSizeSmall),
          Text(
            DateConverter.dateMonthYearTime(date),
            style: robotoRegular.copyWith(
              fontSize: Dimensions.fontSizeSmall,
              color: Theme.of(context).secondaryHeaderColor,
            ),
            textDirection: TextDirection.ltr,
          ),
          const SizedBox(height: Dimensions.paddingSizeDefault),
        ],
      ),
    );
  }
}
