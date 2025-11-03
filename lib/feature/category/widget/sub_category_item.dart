import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:demandium_provider/utils/core_export.dart';
import 'package:http/http.dart' as http;
import 'package:demandium_provider/api/api_client.dart';

class SubCategoryView extends StatefulWidget {
  final List<ServiceSubCategoryModel> subCategoryList;
  const SubCategoryView({super.key, required this.subCategoryList});
  @override
  _SubCategoryViewState createState() => _SubCategoryViewState();
}

class _SubCategoryViewState extends State<SubCategoryView> {
  final userProfileController = Get.find<UserProfileController>();
  bool selectAll = false;
  List<String> selectedIds = [];
  SharedPreferences? sharedPreferences;
  String? token;
  ApiClient? apiClient;

  @override
  void initState() {
    super.initState();
    initPrefs(); // Initialize token and sharedPreferences
    apiClient = Get.find<ApiClient>();
  }

  Future<void> initPrefs() async {
    sharedPreferences = await SharedPreferences.getInstance();
    token = sharedPreferences?.getString(AppConstants.token);
    print("Token: $token");
  }

  void toggleSelectAll(bool? value) {
    setState(() {
      selectAll = value ?? false;
      // Clear previous selections regardless of new value
      selectedIds.clear();

      if (selectAll) {
        selectedIds =
            widget.subCategoryList
                .where((subCategory) => subCategory.isSubscribed != 1)
                .map((subCategory) => subCategory.id ?? '')
                .toList();
      }

      // Update visual state only for non-subscribed items
      for (var subCategory in widget.subCategoryList) {
        if (subCategory.isSubscribed != 1) {
          subCategory.isSubscribed = selectAll ? 2 : 0;
        }
      }

      // Force uncheck if no selectable items
      if (widget.subCategoryList.every((e) => e.isSubscribed == 1)) {
        selectAll = false;
      }
    });
  }

  void toggleSelection(String subCategoryId, bool isSelected) {
    final index = widget.subCategoryList.indexWhere(
      (e) => e.id == subCategoryId,
    );

    if (index != -1 && widget.subCategoryList[index].isSubscribed != 1) {
      setState(() {
        if (isSelected) {
          selectedIds.add(subCategoryId);
          widget.subCategoryList[index].isSubscribed = 2;
        } else {
          selectedIds.remove(subCategoryId);
          widget.subCategoryList[index].isSubscribed = 0;
        }
      });
    }
  }

  void subscribeAll() async {
    // Wait for prefs to load if not yet loaded
    if (sharedPreferences == null || token == null) {
      await initPrefs();
    }

    // Only get newly selected items (isSubscribed == 2)
    List<String> selectedIdsForApi =
        widget.subCategoryList
            .where((e) => e.isSubscribed == 2)
            .map((e) => e.id ?? '')
            .toList();

    if (selectedIdsForApi.isEmpty) {
      Get.snackbar("Notice", "No new categories selected to subscribe.");
      return;
    }

    var response = await changeSubscriptionStatus(selectedIdsForApi);
    if (response.statusCode == 200) {
      setState(() {
        for (var subCategory in widget.subCategoryList) {
          if (subCategory.isSubscribed == 2) {
            subCategory.isSubscribed = 1;
          }
        }
        selectedIds.clear();
        selectAll = false; // Add this line to reset the checkbox
      });
      Get.snackbar("Success", "Subscribed to selected categories!");
    } else {
      Get.snackbar("Error", "Failed to subscribe to selected categories.");
    }
  }

  Future<Response> changeSubscriptionStatus(List<String> ids) async {
    apiClient ??= Get.find<ApiClient>();
    return await apiClient!.postData(AppConstants.changeSubscriptionStatusUrl, {
      'sub_category_id': ids,
    });
  }

  @override
  Widget build(BuildContext context) {
    return widget.subCategoryList.isEmpty &&
            !Get.find<ServiceCategoryController>().isSubCategoryLoading
        ? Center(
          child: Text(
            "no_sub_category_found".tr,
            style: robotoMedium.copyWith(
              fontSize: 16,
              color: Theme.of(context).primaryColorLight,
            ),
          ),
        )
        : Get.find<ServiceCategoryController>().isSubCategoryLoading
        ? const SubCategoryItemShimmer()
        : Column(
          children: [
            // Select All checkbox and Subscribe All button
            Row(
              children: [
                Checkbox(
                  value:
                      widget.subCategoryList.isNotEmpty &&
                              widget.subCategoryList.any(
                                (e) => e.isSubscribed != 1,
                              )
                          ? selectAll
                          : false,
                  onChanged: (value) {
                    toggleSelectAll(value);
                  },
                ),
                Text(
                  "Select All".tr,
                  style: robotoMedium.copyWith(
                    fontSize: Dimensions.fontSizeDefault,
                  ),
                ),
                const Spacer(),
                ElevatedButton(
                  onPressed: subscribeAll,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    elevation: 0,
                    foregroundColor: Colors.blue,
                  ),
                  child: Text(
                    "Subscribe All".tr,
                    style: robotoRegular.copyWith(
                      fontSize: Dimensions.fontSizeDefault,
                      color: Colors.blue,
                    ),
                  ),
                ),
              ],
            ),
            Expanded(
              child: GridView.builder(
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: ResponsiveHelper.isTab(context) ? 2 : 1,
                  mainAxisExtent: 170,
                ),
                controller:
                    Get.find<ServiceCategoryController>().scrollController,
                itemCount: widget.subCategoryList.length,
                physics: const AlwaysScrollableScrollPhysics(),
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  int totalService = 0;
                  for (var element in widget.subCategoryList[index].services!) {
                    if (element.isActive == 1) {
                      totalService++;
                    }
                  }
                  return GetBuilder<ServiceCategoryController>(
                    builder: (allServiceController) {
                      final subCategory = widget.subCategoryList[index];
                      final isSelected = selectedIds.contains(
                        subCategory.id ?? '',
                      ); // Use UUID for comparison
                      final isSubscribed = subCategory.isSubscribed == 1;

                      // Disable selection for already subscribed services
                      return Container(
                        margin: const EdgeInsets.fromLTRB(5, 2, 10, 8),
                        decoration: BoxDecoration(
                          color:
                              isSelected
                                  ? Colors.blue.withOpacity(0.2)
                                  : Theme.of(
                                    context,
                                  ).cardColor, // Light blue for selected items
                          boxShadow: shadow,
                          borderRadius: const BorderRadius.all(
                            Radius.circular(Dimensions.paddingSizeExtraSmall),
                          ),
                        ),
                        child: InkWell(
                          onTap:
                              isSubscribed
                                  ? null
                                  : () {
                                    Get.to(
                                      ServicesScreen(
                                        subcategoryModel:
                                            allServiceController
                                                .serviceSubCategoryList[index],
                                        fromPage: 'category',
                                        index: index,
                                      ),
                                    );
                                  },
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const SizedBox(
                                height: Dimensions.paddingSizeSmall,
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const SizedBox(
                                    width: Dimensions.paddingSizeDefault,
                                  ),
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: CustomImage(
                                      height: 70,
                                      width: 70,
                                      fit: BoxFit.cover,
                                      image:
                                          '${widget.subCategoryList[index].imageFullPath}',
                                    ),
                                  ),
                                  const SizedBox(
                                    width: Dimensions.paddingSizeSmall,
                                  ),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          widget.subCategoryList[index].name
                                              .toString(),
                                          style: robotoMedium.copyWith(
                                            fontSize: Dimensions.fontSizeSmall,
                                          ),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(
                                          height:
                                              Dimensions.paddingSizeExtraSmall -
                                              2,
                                        ),
                                        Text(
                                          widget
                                              .subCategoryList[index]
                                              .description
                                              .toString(),
                                          textAlign: TextAlign.justify,
                                          style: robotoRegular.copyWith(
                                            fontSize:
                                                Dimensions.fontSizeSmall - 1,
                                            color: Theme.of(context)
                                                .textTheme
                                                .bodySmall
                                                ?.color
                                                ?.withValues(alpha: 0.5),
                                          ),
                                          maxLines: 3,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(
                                    width: Dimensions.paddingSizeSmall,
                                  ),
                                ],
                              ),
                              const SizedBox(
                                height: Dimensions.paddingSizeExtraSmall,
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: Dimensions.paddingSizeDefault,
                                ),
                                child: Divider(
                                  thickness: 0.5,
                                  color: Theme.of(context).hintColor,
                                ),
                              ),
                              Row(
                                children: [
                                  Expanded(
                                    flex: 2,
                                    child: TextButton(
                                      style: TextButton.styleFrom(
                                        padding: EdgeInsets.zero,
                                        minimumSize: const Size(1, 40),
                                        backgroundColor: Colors.transparent,
                                      ),
                                      onPressed:
                                          () => Get.to(
                                            ServicesScreen(
                                              subcategoryModel:
                                                  allServiceController
                                                      .serviceSubCategoryList[index],
                                              fromPage: 'category',
                                              index: index,
                                            ),
                                          ),
                                      child: Text(
                                        "${totalService == 1 ? 'service' : 'services'} $totalService",
                                        style: robotoRegular.copyWith(
                                          fontSize:
                                              Get.width < 350
                                                  ? Dimensions.fontSizeSmall - 2
                                                  : Dimensions.fontSizeDefault,
                                          decoration: TextDecoration.underline,
                                          color:
                                              Theme.of(
                                                context,
                                              ).primaryColorLight,
                                        ),
                                      ),
                                    ),
                                  ),
                                  Expanded(
                                    flex: 3,
                                    child: GetBuilder<
                                      ServiceCategoryController
                                    >(
                                      builder: (allService) {
                                        return Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal:
                                                Dimensions.paddingSizeSmall,
                                          ),
                                          child: ElevatedButton(
                                            style: ElevatedButton.styleFrom(
                                              shape: RoundedRectangleBorder(
                                                borderRadius:
                                                    BorderRadius.circular(
                                                      Dimensions.radiusSmall,
                                                    ),
                                                side: BorderSide.none,
                                              ),
                                              minimumSize: Size.zero,
                                              elevation: 0,
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 10,
                                                    vertical: 7,
                                                  ),
                                              disabledBackgroundColor: Theme.of(
                                                    context,
                                                  )
                                                  .colorScheme
                                                  .onSecondaryContainer
                                                  .withValues(alpha: 0.3),
                                              backgroundColor:
                                                  isSubscribed
                                                      ? Theme.of(context)
                                                          .colorScheme
                                                          .onSecondaryContainer
                                                          .withValues(
                                                            alpha: 0.3,
                                                          )
                                                      : Theme.of(
                                                        context,
                                                      ).primaryColor,
                                            ),
                                            onPressed:
                                                isSubscribed
                                                    ? null
                                                    : () {
                                                      Get.find<
                                                            BusinessSubscriptionController
                                                          >()
                                                          .openTrialEndBottomSheet()
                                                          .then((isTrail) {
                                                            if (isTrail) {
                                                              String?
                                                              subCategoryId =
                                                                  widget
                                                                      .subCategoryList[index]
                                                                      .id;
                                                              showCustomBottomSheet(
                                                                child: SubscribeUnsubscribeBottomSheet(
                                                                  isSubscribe:
                                                                      isSubscribed
                                                                          ? false
                                                                          : true,
                                                                  subCategoryModel:
                                                                      widget
                                                                          .subCategoryList[index],
                                                                  index: index,
                                                                  fromPage:
                                                                      'category',
                                                                ),
                                                              );
                                                            }
                                                          });
                                                    },
                                            child: Text(
                                              isSubscribed
                                                  ? "already_subscribed".tr
                                                  : "subscribe".tr,
                                              style: robotoRegular.copyWith(
                                                color:
                                                    isSubscribed
                                                        ? Theme.of(context)
                                                            .colorScheme
                                                            .onSecondaryContainer
                                                        : Colors.white,
                                                fontSize:
                                                    Get.width < 350
                                                        ? Dimensions
                                                                .fontSizeSmall -
                                                            2
                                                        : Dimensions
                                                            .fontSizeSmall,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                        );
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            ),
            Get.find<ServiceCategoryController>().isPaginationLoading
                ? CircularProgressIndicator(color: Theme.of(context).hoverColor)
                : const SizedBox.shrink(),
          ],
        );
  }
}

class ApiResponse {
  final bool success;
  ApiResponse({required this.success});

  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(success: json['success']);
  }
}
