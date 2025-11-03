import 'dart:convert';
import 'package:demandium_provider/utils/app_constants.dart';
import 'package:demandium_provider/utils/core_export.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:http/http.dart' as http;

class KycController extends GetxController {
  var isLoading = false.obs;

  final SharedPreferences sharedPreferences = Get.find<SharedPreferences>();
  String? get languageCode =>
      sharedPreferences.getString(AppConstants.languageCode);

  /// Send KYC OTP / Start KYC
  Future<void> fetchKycDetails() async {
    try {
      await Get.showOverlay(
        asyncFunction: () async {
          isLoading.value = true;
          final token = sharedPreferences.getString(AppConstants.token);
          final response = await http.post(
            Uri.parse('https://vfix4u.com/api/v1/provider/esign/send-otp'),
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Authorization': 'Bearer $token',
              AppConstants.localizationKey:
                  languageCode ?? AppConstants.languages[0].languageCode!,
            },
          );

          if (response.statusCode == 200) {
            Get.snackbar(
              "Success",
              "E-KYC sent successfully to your registered Email.\nKindly check your inbox.",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              colorText: Colors.white,
              icon: const Icon(Icons.check_circle_outline, color: Colors.white),
              margin: const EdgeInsets.all(16),
              borderRadius: 10,
              duration: const Duration(seconds: 4),
            );
          } else {
            Get.snackbar(
              "Error",
              "Failed to send E-KYC",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red,
              colorText: Colors.white,
              icon: const Icon(Icons.error_outline, color: Colors.white),
              margin: const EdgeInsets.all(16),
              borderRadius: 10,
              duration: const Duration(seconds: 4),
            );
          }
        },
        loadingWidget: const Center(child: CircularProgressIndicator()),
      );
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }

  /// Check KYC Status
  Future<void> fetchKycStatus() async {
    try {
      await Get.showOverlay(
        asyncFunction: () async {
          isLoading.value = true;
          final token = sharedPreferences.getString(AppConstants.token);
          final response = await http.get(
            Uri.parse(
              'https://vfix4u.com/api/v1/provider/refresh-esign-status',
            ),
            headers: {
              'Content-Type': 'application/json; charset=UTF-8',
              'Authorization': 'Bearer $token',
              AppConstants.localizationKey:
                  languageCode ?? AppConstants.languages[0].languageCode!,
            },
          );

          if (response.statusCode == 200) {
            final data = jsonDecode(response.body);
            Get.snackbar(
              "E-KYC Status",
              "${data['message']}",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.green,
              colorText: Colors.white,
              icon: const Icon(Icons.check_circle_outline, color: Colors.white),
              margin: const EdgeInsets.all(16),
              borderRadius: 10,
              duration: const Duration(seconds: 4),
            );
          } else {
            Get.snackbar(
              "Error",
              "Failed to fetch KYC details",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red,
              colorText: Colors.white,
              icon: const Icon(Icons.error_outline, color: Colors.white),
              margin: const EdgeInsets.all(16),
              borderRadius: 10,
              duration: const Duration(seconds: 4),
            );
          }
        },
        loadingWidget: const Center(child: CircularProgressIndicator()),
      );
    } catch (e) {
      Get.snackbar('Error', e.toString());
    } finally {
      isLoading.value = false;
    }
  }
}

class KycScreen extends StatelessWidget {
  final KycController controller = Get.put(KycController());

  KycScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "KYC Details",
          style: TextStyle(fontWeight: FontWeight.w600, fontSize: 18),
        ),
        automaticallyImplyLeading: true,
      ),
      body: GetBuilder<UserProfileController>(
        builder: (userProfileController) {
          final docStatus =
              userProfileController
                  .providerModel
                  ?.content
                  ?.providerInfo
                  ?.owner
                  ?.doc_status;

          Color statusColor;
          String statusText;

          if (docStatus == null) {
            statusColor = Colors.grey;
            statusText = "Not Started";
          } else {
            statusColor = Colors.blue;
            statusText = docStatus.toString();
          }

          return Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // KYC Status section
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 14,
                  ),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(12),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.08),
                        blurRadius: 6,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        "KYC Status",
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text(
                        statusText,
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // Start KYC button
                if (docStatus == null)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        controller.fetchKycDetails();
                      },
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        "Start KYC",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),

                const SizedBox(height: 10),

                // Check KYC Status button
                if (docStatus != 'completed' ||
                    docStatus != 'signed' ||
                    docStatus != 'success' ||
                    docStatus != null)
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: () async {
                        await controller.fetchKycStatus();
                        final userController =
                            Get.find<UserProfileController>();
                        await userController.getProviderInfo(reload: true);
                      },
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        side: BorderSide(
                          color: Theme.of(context).primaryColor,
                          width: 1.2,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(
                        "Check KYC Status",
                        style: TextStyle(fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
