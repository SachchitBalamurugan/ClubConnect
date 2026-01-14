import 'package:bpa_2026_event_app/cores/consts/consts.dart';

class PrimaryTexteditingController {
  final emailController = TextEditingController();
final nameController= TextEditingController();
  final schoolController= TextEditingController();
  final passwordController = TextEditingController();
  final usernameController = TextEditingController();
  final fullnameController = TextEditingController();
  final searchController = TextEditingController();
  final customerNameController = TextEditingController();
  final currentBalanceController = TextEditingController();
  final addressController = TextEditingController();
  final partyNameController = TextEditingController();
  final phoneController = TextEditingController();
  final otpController = TextEditingController();
  final panController = TextEditingController();
  final itemNameController = TextEditingController();
  final categoryController = TextEditingController();
  final stockController = TextEditingController();
  final salePriceController = TextEditingController();
  final purchasePriceController = TextEditingController();
  final contactTypeController = TextEditingController();
  final unitController = TextEditingController();
  final baseUnitController = TextEditingController();
  final businessNameController = TextEditingController();
  final shopNameController = TextEditingController();
  final canController = TextEditingController();
  final paidAmountController = TextEditingController();

  final pw1Controller = TextEditingController();
  final pw2Controller = TextEditingController();

  // purchase and sale
  final fullPurchasePriceController = TextEditingController();
  final halfPurchasePriceController = TextEditingController();
  final quarterPurchasePriceController = TextEditingController();
  final bigBottlePurchasePriceController = TextEditingController();
  final smallBottlePurchasePriceController = TextEditingController();
  final noteController = TextEditingController();

  // sale
  final fullSalePriceController = TextEditingController();
  final halfSalePriceController = TextEditingController();
  final quarterSalePriceController = TextEditingController();
  final bigBottleSalePriceController = TextEditingController();
  final smallBottleSalePriceController = TextEditingController();

  // related to amount
  final conversionFactorController = TextEditingController();
  final discountController = TextEditingController();
  final taxController = TextEditingController();
  final expenseItemController = TextEditingController();
  final quantityController = TextEditingController();
  final rateController = TextEditingController();
  final amountController = TextEditingController();

  final sellerNameController = TextEditingController();
  final sellerCompnayController = TextEditingController();
  final descriptionController = TextEditingController();
  final dateController = TextEditingController();

  final expirtyDateController = TextEditingController();

  final openingBalanceController = TextEditingController();
  final creditLimitController = TextEditingController();
  final lowStockThresholdController = TextEditingController();

  // size
  final fullCaseController = TextEditingController();
  final halfCaseController = TextEditingController();
  final quarterCaseController = TextEditingController();
  final fullBottleController = TextEditingController();
  final smallBottleController = TextEditingController();

  // case
  final bigBottleCaseController = TextEditingController();
  final smallBottleCaseController = TextEditingController();
  final canCaseController = TextEditingController();

  /// Clears all controllers
  void clearAll() {
    emailController.clear();
    passwordController.clear();
    usernameController.clear();
    fullnameController.clear();
  schoolController.clear();

    pw1Controller.clear();
    pw2Controller.clear();
    searchController.clear();
    customerNameController.clear();
    currentBalanceController.clear();
    contactTypeController.clear();
    canController.clear();
    bigBottleCaseController.clear();
    smallBottleCaseController.clear();
    canCaseController.clear();
    shopNameController.clear();
    paidAmountController.clear();
    fullPurchasePriceController.clear();
    halfPurchasePriceController.clear();
    quarterPurchasePriceController.clear();
    bigBottlePurchasePriceController.clear();
    smallBottlePurchasePriceController.clear();
    fullSalePriceController.clear();
    halfSalePriceController.clear();
    quarterSalePriceController.clear();
    bigBottleSalePriceController.clear();
    smallBottleSalePriceController.clear();
    discountController.clear();
    conversionFactorController.clear();
    addressController.clear();
    partyNameController.clear();
    phoneController.clear();
    otpController.clear();
    panController.clear();
    itemNameController.clear();
    categoryController.clear();
    stockController.clear();
    unitController.clear();
    baseUnitController.clear();
    salePriceController.clear();
    purchasePriceController.clear();
    businessNameController.clear();
    expenseItemController.clear();
    quantityController.clear();
    rateController.clear();
    amountController.clear();
    noteController.clear();
    sellerNameController.clear();
    sellerCompnayController.clear();
    descriptionController.clear();
    dateController.clear();
    expirtyDateController.clear();
    openingBalanceController.clear();
    creditLimitController.clear();
    lowStockThresholdController.clear();
    fullCaseController.clear();
    halfCaseController.clear();
    quarterCaseController.clear();
    fullBottleController.clear();
    smallBottleController.clear();
  }

  /// Dispose all controllers
  void dispose() {
    schoolController.dispose();
    canController.dispose();
    emailController.dispose();
    passwordController.dispose();
    usernameController.dispose();
    fullnameController.dispose();
    businessNameController.dispose();
    searchController.dispose();
    customerNameController.dispose();
    currentBalanceController.dispose();
    contactTypeController.dispose();

    pw1Controller.dispose();
    pw2Controller.dispose();

    bigBottleCaseController.dispose();
    smallBottleCaseController.dispose();
    canCaseController.dispose();
    shopNameController.dispose();
    paidAmountController.dispose();

    fullPurchasePriceController.dispose();
    halfPurchasePriceController.dispose();
    quarterPurchasePriceController.dispose();
    bigBottlePurchasePriceController.dispose();
    smallBottlePurchasePriceController.dispose();

    fullSalePriceController.dispose();
    halfSalePriceController.dispose();
    quarterSalePriceController.dispose();
    bigBottleSalePriceController.dispose();
    smallBottleSalePriceController.dispose();
    discountController.dispose();
    taxController.dispose();
    conversionFactorController.dispose();

    addressController.dispose();
    partyNameController.dispose();
    phoneController.dispose();
    otpController.dispose();
    panController.dispose();
    itemNameController.dispose();
    categoryController.dispose();
    stockController.dispose();
    salePriceController.dispose();
    purchasePriceController.dispose();

    expenseItemController.dispose();
    quantityController.dispose();
    rateController.dispose();
    amountController.dispose();
    noteController.dispose();

    sellerNameController.dispose();
    sellerCompnayController.dispose();
    descriptionController.dispose();
    dateController.dispose();

    expirtyDateController.dispose();

    openingBalanceController.dispose();
    creditLimitController.dispose();
    lowStockThresholdController.dispose();

    fullCaseController.dispose();
    halfCaseController.dispose();
    quarterCaseController.dispose();
    fullBottleController.dispose();
    smallBottleController.dispose();

    unitController.dispose();
    baseUnitController.dispose();
  }
}
