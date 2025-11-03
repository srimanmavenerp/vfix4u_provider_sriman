import 'package:get/get.dart';
import 'package:demandium_provider/utils/core_export.dart';

class AccountInformation extends StatefulWidget {
  const AccountInformation({super.key});
  @override
  State<AccountInformation> createState() => _AccountInformationState();
}

class _AccountInformationState extends State<AccountInformation> {
  JustTheController tooltipController = JustTheController();

  @override
  void initState() {
    super.initState();
    Get.find<UserProfileController>().getProviderInfo(reload: true);
    Get.find<UserProfileController>().updateNumberOfTimeShowingDialog();
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      color: Theme.of(context).primaryColor,
      backgroundColor: Theme.of(context).cardColor,
      onRefresh:
          () async =>
              Get.find<UserProfileController>().getProviderInfo(reload: true),
      child: Scaffold(
        backgroundColor: Theme.of(context).colorScheme.surface,
        appBar: CustomAppBar(title: "account_information".tr),
        body: GetBuilder<UserProfileController>(
          builder: (userProfileController) {
            double total =
                (double.tryParse(
                      userProfileController
                              .providerModel!
                              .content!
                              .providerInfo!
                              .owner!
                              .account!
                              .balancePending ??
                          '0',
                    ) ??
                    0) +
                (double.tryParse(
                      userProfileController
                              .providerModel!
                              .content!
                              .providerInfo!
                              .owner!
                              .account!
                              .receivedBalance ??
                          '0',
                    ) ??
                    0) +
                (double.tryParse(
                      userProfileController
                              .providerModel!
                              .content!
                              .providerInfo!
                              .owner!
                              .account!
                              .totalWithdrawn ??
                          '0',
                    ) ??
                    0) +
                (double.tryParse(
                      userProfileController
                              .providerModel!
                              .content!
                              .providerInfo!
                              .owner!
                              .account!
                              .accountReceivable ??
                          '0',
                    ) ??
                    0);

            print("Total: $total");

            print(
              "${userProfileController.providerModel?.content?.providerInfo?.owner?.account}",
            );

            double receivableAmount =
                double.tryParse(
                  userProfileController
                          .providerModel
                          ?.content
                          ?.providerInfo
                          ?.owner
                          ?.account
                          ?.accountReceivable ??
                      "0",
                ) ??
                0;
            double payableAmount =
                double.tryParse(
                  userProfileController
                          .providerModel
                          ?.content
                          ?.providerInfo
                          ?.owner
                          ?.account
                          ?.accountPayable ??
                      "0",
                ) ??
                0;
            TransactionType transactionType = userProfileController
                .getTransactionType(payableAmount, receivableAmount);

            return Stack(
              children: [
                SingleChildScrollView(
                  child: Column(
                    children: [
                      transactionType == TransactionType.none
                          ? const SizedBox(
                            height: Dimensions.paddingSizeDefault,
                          )
                          : CollectCashCard(tooltipController),
                      Container(
                        padding: const EdgeInsets.only(
                          left: 30,
                          right: 30,
                          top: 10,
                          bottom: 15,
                        ),
                        child: Center(
                          // Centers the RichText horizontally
                          child: RichText(
                            textAlign:
                                TextAlign
                                    .center, // Center the text inside RichText
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: " Note: ",
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                TextSpan(
                                  text:
                                      "All payout-related GST settlements will be processed after the 25th of every month.",
                                  style: TextStyle(
                                    color: Colors.black,
                                    fontWeight: FontWeight.normal,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingSizeDefault,
                        ),
                        child: Row(
                          children: [
                            Visibility(
                              visible: false,
                              child: TransactionCard(
                                amount: PriceConverter.convertPrice(
                                  double.tryParse(
                                    userProfileController
                                        .providerModel!
                                        .content!
                                        .providerInfo!
                                        .owner!
                                        .account!
                                        .accountPayable!,
                                  ),
                                ),
                                amountTextColor: Colors.red,
                                title: "payable_balance".tr,
                                borderColor: Colors.red.shade100,
                                backgroundColor:
                                    Get.isDarkMode
                                        ? Theme.of(context).cardColor
                                        : Colors.red.shade50,
                              ),
                            ),
                            const SizedBox(width: 8),
                            TransactionCard(
                              amount: PriceConverter.convertPrice(
                                double.tryParse(
                                  userProfileController
                                      .providerModel!
                                      .content!
                                      .providerInfo!
                                      .owner!
                                      .account!
                                      .accountReceivable!,
                                ),
                              ),
                              amountTextColor: Colors.blue,
                              title: "receivable_balance".tr,
                              borderColor: Colors.blue.shade100,
                              backgroundColor:
                                  Get.isDarkMode
                                      ? Theme.of(context).cardColor
                                      : Colors.blue.shade50,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: Dimensions.paddingSizeSmall),

                      Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingSizeDefault,
                        ),
                        child: Row(
                          children: [
                            TransactionCard(
                              amount: PriceConverter.convertPrice(
                                double.tryParse(
                                  userProfileController
                                      .providerModel!
                                      .content!
                                      .providerInfo!
                                      .owner!
                                      .account!
                                      .balancePending!,
                                ),
                              ),
                              amountTextColor: Colors.blue,
                              title: "pending_withdrawn".tr,
                              borderColor: Colors.blue.shade100,
                              backgroundColor:
                                  Get.isDarkMode
                                      ? Theme.of(context).cardColor
                                      : Colors.blue.shade50,
                            ),
                            const SizedBox(width: 8),
                            TransactionCard(
                              amount: PriceConverter.convertPrice(
                                double.tryParse(
                                  userProfileController
                                      .providerModel!
                                      .content!
                                      .providerInfo!
                                      .owner!
                                      .account!
                                      .totalWithdrawn!,
                                ),
                              ),
                              amountTextColor: Colors.green,
                              title: "already_withdrawn".tr,
                              borderColor: Colors.green.shade100,
                              backgroundColor:
                                  Get.isDarkMode
                                      ? Theme.of(context).cardColor
                                      : Colors.green.shade50,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: Dimensions.paddingSizeSmall),

                      Container(
                        margin: const EdgeInsets.symmetric(
                          horizontal: Dimensions.paddingSizeDefault,
                        ),
                        child: Row(
                          children: [
                            TransactionCard(
                              amount: PriceConverter.convertPrice((total!)),
                              amountTextColor: Colors.orangeAccent,
                              title: "total_earning".tr,
                              borderColor: Colors.orangeAccent.shade100,
                              backgroundColor:
                                  Get.isDarkMode
                                      ? Theme.of(context).cardColor
                                      : Colors.orange.shade50,
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: Dimensions.paddingSizeSmall),

                      const TransactionChart(),

                      const SizedBox(height: Dimensions.paddingSizeDefault),

                      CustomButton(
                        height: 40,
                        width: 200,
                        btnTxt: "see_withdraw_history".tr,
                        onPressed: () => Get.toNamed(RouteHelper.transactions),
                      ),

                      const SizedBox(height: Dimensions.paddingSizeLarge),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
