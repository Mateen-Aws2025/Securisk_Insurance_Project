import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:http/http.dart';
import 'package:loginapp/Colours.dart';
import 'package:loginapp/FreshPolicyFields/CorporateDetails.dart';
import 'package:loginapp/FreshPolicyFields/CustonDropdown.dart';
import 'package:loginapp/Service.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:toastification/toastification.dart';

late String? prodCategoryId;

late String productId;

final TextEditingController NameOftheInsurer = TextEditingController();

final TextEditingController Address = TextEditingController();

final TextEditingController EmailId = TextEditingController();
final TextEditingController policyType = TextEditingController();

final TextEditingController PhoneNumber = TextEditingController();

final TextEditingController NameOfTheIntermediary = TextEditingController();

// final TextEditingController Customdropdown = TextEditingController();

final TextEditingController IntermediateEmailId = TextEditingController();

final TextEditingController IntermediateContactName = TextEditingController();

final TextEditingController ContactName = TextEditingController();

final TextEditingController IntermediatePhoneNumber = TextEditingController();

final TextEditingController nameOfTheTpa = TextEditingController();

final TextEditingController TpaContactName = TextEditingController();

final TextEditingController TpaEmail = TextEditingController();

final TextEditingController TpaPhoneNumber = TextEditingController();

final TextEditingController appStatus = TextEditingController();

final TextEditingController createDate = TextEditingController();

String? EditFreshCropNatureofBusiness;

// ignore: must_be_immutable
class EditCorporateDetails extends StatefulWidget {
  late String rfid;

  EditCorporateDetails({super.key, required this.rfid});

  @override
  EditCorporateDetailsState createState() => EditCorporateDetailsState();

  Future<void> updateCorporateDetails(BuildContext context) async {
    var body = {
      "rfqId": rfid,
      "insuredName": NameOftheInsurer.text,
      "address": Address.text,
      "nob": EditFreshCropNatureofBusiness,
      // "customdropdown": customdropdownfield.text,
      "contactName": ContactName.text,
      "email": EmailId.text,
      "phNo": PhoneNumber.text,
      "intermediaryName": NameOfTheIntermediary.text,
      "intermediaryContactName": IntermediateContactName.text,
      "intermediaryEmail": IntermediateEmailId.text,
      "intermediaryPhNo": IntermediatePhoneNumber.text,
      "tpaName": nameOfTheTpa.text,
      "tpaContactName": TpaContactName.text,
      "tpaEmail": TpaEmail.text,
      "tpaPhNo": TpaPhoneNumber.text,
      "prodCategoryId": prodCategoryId,
      "productId": productId,
      "policyType": policyType.text,
      "appStatus": appStatus.text,
      "createDate": createDate.text
    };

    var headers = await ApiServices.getHeaders();
    Response response = await http.put(
      Uri.parse(ApiServices.baseUrl +
          ApiServices.Update_Corporate_Details_EndPoint +
          rfid),
      headers: headers,
      body: jsonEncode(body),
    );
    if (response.statusCode == 200 || response.statusCode == 201) {
      toastification.showSuccess(
        context: context,
        autoCloseDuration: Duration(seconds: 2),
        title: 'CorporateDetails saved successfully',
      );
    } else if (response.statusCode == 403) {
    } else {
      toastification.showError(
        context: context,
        autoCloseDuration: Duration(seconds: 2),
        title: 'CorporateDetails failed to save...!',
      );
    }
  }
}

class EditCorporateDetailsState extends State<EditCorporateDetails> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();
  // ignore: unused_field
  String _nameOfTheBusinessHasError = "";

  bool validateDetails() {
    if (NatureofBusiness == null || NatureofBusiness!.isEmpty == true) {
      setState(() {
        _nameOfTheBusinessHasError = 'Please select an option';
      });
    } else {
      setState(() {
        _nameOfTheBusinessHasError = 'Please select an option';
      });
    }
    if (formKey.currentState == null) {
      return false; // Handle the case when formKey or currentState is null
    }

    bool status = formKey.currentState!.validate();

    return status;
  }

  String? validateString(String? value) {
    if (value?.isEmpty ?? true) {
      return 'Field is mandatory';
    }
    return null;
  }

  String? validateEmail(String? value) {
    final RegExp emailRegex =
        RegExp(r'^[a-z0-9._%+-]+@[a-z0-9.-]+\.[a-z]{2,}$');
    if (value?.isEmpty ?? true) {
      return 'Field is mandatory';
    } else if (!emailRegex.hasMatch(value!)) {
      return "Invalid email address";
    }
    return null;
  }

  String? validatePhoneNumber(String? value) {
    final RegExp phoneRegex = RegExp(r'^[0-9]{10}$');
    if (value?.isEmpty ?? true) {
      return 'Field is mandatory';
    } else if (!phoneRegex.hasMatch(value!)) {
      return "Invalid Phone number";
    }
    return null;
  }

  Map<String, dynamic> apiData = {};
  Future<void> getCorporateDetails() async {
    String rfid = widget.rfid;
    var headers = await ApiServices.getHeaders();

    Response response = await http.get(
      Uri.parse(ApiServices.baseUrl +
          ApiServices.EditCorporate_Details_EndPoint +
          rfid),
      headers: headers,
    );

    if (response.statusCode == 200 || response.statusCode == 201) {
      final jsonData = json.decode(response.body);

      setState(() {
        NameOftheInsurer.text = jsonData["corporateDetails"]['insuredName'];
        Address.text = jsonData["corporateDetails"]['address'];
        appStatus.text = jsonData["corporateDetails"]['appStatus'];
        createDate.text = jsonData["corporateDetails"]['createDate'];
        ContactName.text = jsonData["corporateDetails"]['contactName'];
        EmailId.text = jsonData["corporateDetails"]['email'];
        policyType.text = jsonData["corporateDetails"]['policyType'];
        prodCategoryId =
            jsonData["corporateDetails"]['prodCategoryId'].toString();
        PhoneNumber.text = jsonData["corporateDetails"]['phNo'];
        EditFreshCropNatureofBusiness = jsonData["corporateDetails"]['nob'];
        productId = jsonData["corporateDetails"]['productId'].toString();
        IntermediateEmailId.text =
            jsonData["corporateDetails"]['intermediaryEmail'];
        IntermediateContactName.text =
            jsonData["corporateDetails"]['intermediaryContactName'];
        NameOfTheIntermediary.text =
            jsonData["corporateDetails"]['intermediaryName'];
        IntermediatePhoneNumber.text =
            jsonData["corporateDetails"]['intermediaryPhNo'];

        setEditprodCategoryId();
      });
    } else {}
  }

  void setEditprodCategoryId() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('EditprodCategoryId', productId);
  }

  @override
  void initState() {
    super.initState();
    getCorporateDetails();
  }

  String? _nameOftheInsurerHasError = ""; // Track validation error
  // ignore: unused_field
  String? _EditCropNameOfTheBusinessHasError = ""; // Track validation error
  String? _phoneNumberHasError = ""; // Track validation error
  String? _addressControllerHasError = ""; // Track validation error
  String? _emailIdHasError = ""; // Track validation error
  String? _nameOfTheIntermediaryHasError = ""; // Track validation error
  String? _intermediateEmailIdHasError = ""; // Track validation error
  String? _intermediateContactNameHasError = ""; // Track validation error
  String? _contactNameHasError = ""; // Track validation error
  String? _intermediatePhoneNumberError = ""; // Track validation error

  List<String> productCategories = [
    'IT/ITES',
    'Manufacturing',
    'Pharma',
    'Government',
    'Infrastructure',
    'Shipping',
    'Processing',
    'Agriculture',
    'Custom'
  ];
  void clearValidationErrors() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context as BuildContext).size.height;
    double screenWidth = MediaQuery.of(context as BuildContext).size.width;

    return Form(
      key: formKey,
      child: Container(
        height: screenHeight * 0.8,
        child: IntrinsicHeight(
          child: Row(
            children: [
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: EdgeInsets.only(top: 0),
                    child: Column(
                      children: [
                        Padding(
                          padding: EdgeInsets.all(0),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment
                                .start, // Align children to the left
                            crossAxisAlignment: CrossAxisAlignment
                                .start, // Align children to the start of the cross axis (left)
                            children: [
                              AppBar(
                                toolbarHeight: SecureRiskColours.AppbarHeight,
                                backgroundColor: SecureRiskColours.appBarColor,
                                title: Text(
                                  "Details",
                                  style: GoogleFonts.poppins(
                                    color: Colors.black,
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                elevation: 5,
                                automaticallyImplyLeading: false,
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: 10.0),
                                child: Text("Name of Insured/Proposer",
                                    style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: Color.fromRGBO(25, 26, 25, 1))),
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: 10.0),
                                child: SizedBox(
                                  height: _nameOftheInsurerHasError == null ||
                                          _nameOftheInsurerHasError!.isEmpty
                                      ? 40.0
                                      : 65.0,
                                  width: screenWidth * 0.23,
                                  child: Padding(
                                    padding: EdgeInsets.only(bottom: 2),
                                    child: Material(
                                      shadowColor: Colors.white,
                                      borderRadius:
                                          BorderRadius.all(Radius.circular(3)),
                                      child: TextFormField(
                                        controller: NameOftheInsurer,
                                        onChanged: (_) =>
                                            clearValidationErrors(),
                                        decoration: InputDecoration(
                                          hintText: 'Name of Insurer/Proposer',
                                          hintStyle:
                                              GoogleFonts.poppins(fontSize: 13),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.all(
                                                Radius.circular(3)),
                                            borderSide: BorderSide(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        validator: (value) {
                                          _nameOftheInsurerHasError =
                                              validateString(value);
                                          return _nameOftheInsurerHasError;
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: 10.0),
                                child: Text("Address",
                                    style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: Color.fromRGBO(25, 26, 25, 1))),
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: 10.0),
                                child: SizedBox(
                                  height: _addressControllerHasError == null ||
                                          _addressControllerHasError!.isEmpty
                                      ? 40.0
                                      : 65.0,
                                  width: screenWidth * 0.23,
                                  child: Padding(
                                    padding: EdgeInsets.only(bottom: 2),
                                    child: Material(
                                      shadowColor: Colors.white,
                                      borderRadius:
                                          BorderRadius.all(Radius.circular(3)),
                                      child: TextFormField(
                                        controller: Address,
                                        onChanged: (_) =>
                                            clearValidationErrors(),
                                        decoration: InputDecoration(
                                          hintText: 'Address',
                                          hintStyle:
                                              GoogleFonts.poppins(fontSize: 13),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.all(
                                                Radius.circular(3)),
                                            borderSide: BorderSide(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        validator: (value) {
                                          setState(() {
                                            _addressControllerHasError =
                                                validateString(value);
                                          });
                                          return _addressControllerHasError;
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: 10.0),
                                child: Text("Nature Of Business",
                                    style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: Color.fromRGBO(25, 26, 25, 1))),
                              ),
                              SizedBox(
                                width: 300.0,
                                height: 50,
                                child: Padding(
                                  padding: EdgeInsets.only(top: 10),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      border: Border.all(
                                        // Set the border properties
                                        color: Color.fromARGB(9, 214, 15,
                                            15), // Set the desired border color here
                                        width: 2.0, // Set the border width
                                      ),
                                      borderRadius: BorderRadius.circular(
                                          8.0), // Optionally, add border radius
                                    ),
                                    child: CustomDropdown(
                                      value: EditFreshCropNatureofBusiness,
                                      onChanged: (String? newValue) {
                                        setState(() {
                                          EditFreshCropNatureofBusiness =
                                              newValue;
                                        });
                                      },
                                      items: [
                                        DropdownMenuItem<String>(
                                          child: Text(
                                            'Nature of the Business',
                                            style: GoogleFonts.poppins(
                                              fontSize: 12.0,
                                              color: Color.fromARGB(
                                                  255, 146, 146, 146),
                                            ),
                                          ), // default label
                                        ),
                                        ...productCategories
                                            .map((String option) {
                                          return DropdownMenuItem<String>(
                                            value: option,
                                            child: Text(
                                              option,
                                              style: GoogleFonts.poppins(
                                                fontSize: 14.0,
                                              ),
                                            ),
                                          );
                                        }).toList(),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                              if (policyType == 'Custom')
                                Padding(
                                  padding: EdgeInsets.only(top: 8.0),
                                  child: SizedBox(
                                    height: _contactNameHasError == null ||
                                            _contactNameHasError!.isEmpty
                                        ? 40.0
                                        : 65.0,
                                    width: screenWidth * 0.23,
                                    child: Padding(
                                      padding: EdgeInsets.only(bottom: 2),
                                      child: Material(
                                        shadowColor: Colors.white,
                                        borderRadius: BorderRadius.all(
                                            Radius.circular(3)),
                                        child: TextFormField(
                                          onChanged: (_) =>
                                              clearValidationErrors(),
                                          controller: customdropdownfield,
                                          decoration: InputDecoration(
                                            hintText: 'Custom Business',
                                            hintStyle: GoogleFonts.poppins(
                                                fontSize: 13),
                                            border: OutlineInputBorder(
                                              borderRadius: BorderRadius.all(
                                                Radius.circular(3),
                                              ),
                                              borderSide: BorderSide(
                                                color: Colors.white,
                                              ),
                                            ),
                                          ),
                                          validator: (value) {
                                            setState(() {
                                              _contactNameHasError =
                                                  validateString(value);
                                            });
                                            return _contactNameHasError;
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              Padding(
                                padding: EdgeInsets.only(top: 10.0),
                                child: Text("Contact Name",
                                    style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: Color.fromRGBO(25, 26, 25, 1))),
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: 8.0),
                                child: SizedBox(
                                  height: _contactNameHasError == null ||
                                          _contactNameHasError!.isEmpty
                                      ? 40.0
                                      : 65.0,
                                  width: screenWidth * 0.23,
                                  child: Padding(
                                    padding: EdgeInsets.only(bottom: 2),
                                    child: Material(
                                      shadowColor: Colors.white,
                                      borderRadius:
                                          BorderRadius.all(Radius.circular(3)),
                                      child: TextFormField(
                                        onChanged: (_) =>
                                            clearValidationErrors(),
                                        controller: ContactName,
                                        decoration: InputDecoration(
                                          hintText: 'Contact Name',
                                          hintStyle:
                                              GoogleFonts.poppins(fontSize: 13),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(3),
                                            ),
                                            borderSide: BorderSide(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        validator: (value) {
                                          setState(() {
                                            _contactNameHasError =
                                                validateString(value);
                                          });
                                          return _contactNameHasError;
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: 10.0),
                                child: Text("Email Id",
                                    style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: Color.fromRGBO(25, 26, 25, 1))),
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: 8.0),
                                child: SizedBox(
                                  height: _emailIdHasError == null ||
                                          _emailIdHasError!.isEmpty
                                      ? 40.0
                                      : 65.0,
                                  width: screenWidth * 0.23,
                                  child: Padding(
                                    padding: EdgeInsets.only(bottom: 2),
                                    child: Material(
                                      shadowColor: Colors.white,
                                      borderRadius:
                                          BorderRadius.all(Radius.circular(3)),
                                      child: TextFormField(
                                        onChanged: (_) =>
                                            clearValidationErrors(),
                                        controller: EmailId,
                                        decoration: InputDecoration(
                                          hintText: 'Email Id',
                                          hintStyle:
                                              GoogleFonts.poppins(fontSize: 13),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(3),
                                            ),
                                            borderSide: BorderSide(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        validator: (value) {
                                          setState(() {
                                            _emailIdHasError =
                                                validateEmail(value);
                                          });
                                          return _emailIdHasError;
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: 10.0),
                                child: Text("Phone Number",
                                    style: GoogleFonts.poppins(
                                        fontSize: 14,
                                        color: Color.fromRGBO(25, 26, 25, 1))),
                              ),
                              Padding(
                                padding: EdgeInsets.only(top: 8.0),
                                child: SizedBox(
                                  height: _phoneNumberHasError == null ||
                                          _phoneNumberHasError!.isEmpty
                                      ? 40.0
                                      : 65.0,
                                  width: screenWidth * 0.23,
                                  child: Padding(
                                    padding: EdgeInsets.only(bottom: 2),
                                    child: Material(
                                      shadowColor: Colors.white,
                                      borderRadius:
                                          BorderRadius.all(Radius.circular(3)),
                                      child: TextFormField(
                                        onChanged: (_) =>
                                            clearValidationErrors(),
                                        inputFormatters: [
                                          FilteringTextInputFormatter
                                              .digitsOnly // Allow only numeric input
                                        ],
                                        controller: PhoneNumber,
                                        decoration: InputDecoration(
                                          hintText: 'Phone Number',
                                          hintStyle:
                                              GoogleFonts.poppins(fontSize: 13),
                                          border: OutlineInputBorder(
                                            borderRadius: BorderRadius.all(
                                              Radius.circular(3),
                                            ),
                                            borderSide: BorderSide(
                                              color: Colors.white,
                                            ),
                                          ),
                                        ),
                                        validator: (value) {
                                          setState(() {
                                            _phoneNumberHasError =
                                                validatePhoneNumber(value);
                                          });
                                          return _phoneNumberHasError;
                                        },
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      ],
                    ),
                  ),
                ),
              ),
              Container(
                height: screenHeight * 0.78,
                child: VerticalDivider(
                  color: Color.fromARGB(255, 82, 81, 81),
                  thickness: 1,
                ),
              ),
              Expanded(
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(top: 02),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment
                              .start, // Align children to the left
                          crossAxisAlignment: CrossAxisAlignment
                              .start, // Align children to the start of the cross axis (left)
                          children: [
                            AppBar(
                              toolbarHeight: SecureRiskColours.AppbarHeight,
                              backgroundColor: SecureRiskColours.appBarColor,
                              title: Text(
                                "Intermediary Details",
                                style: GoogleFonts.poppins(
                                  color: Colors.black,
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              elevation: 5,
                              automaticallyImplyLeading: false,
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: 10.0),
                              child: Text("Name of the Intermediary",
                                  style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: Color.fromRGBO(25, 26, 25, 1))),
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: 10.0),
                              child: SizedBox(
                                height: _nameOfTheIntermediaryHasError ==
                                            null ||
                                        _nameOfTheIntermediaryHasError!.isEmpty
                                    ? 40.0
                                    : 65.0,
                                width: screenWidth * 0.23,
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: 2),
                                  child: Material(
                                    shadowColor: Colors.white,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(3)),
                                    child: TextFormField(
                                      onChanged: (_) => clearValidationErrors(),
                                      controller: NameOfTheIntermediary,
                                      decoration: InputDecoration(
                                        hintText: 'Name of the Intermediary',
                                        hintStyle:
                                            GoogleFonts.poppins(fontSize: 13),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(3),
                                          ),
                                          borderSide: BorderSide(
                                            color: Color.fromARGB(
                                                255, 151, 16, 16),
                                          ),
                                        ),
                                      ),
                                      validator: (value) {
                                        setState(() {
                                          _nameOfTheIntermediaryHasError =
                                              validateString(value);
                                        });
                                        return _nameOfTheIntermediaryHasError;
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: 10.0),
                              child: Text("Contact Name",
                                  style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: Color.fromRGBO(25, 26, 25, 1))),
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: 8.0),
                              child: SizedBox(
                                height:
                                    _intermediateContactNameHasError == null ||
                                            _intermediateContactNameHasError!
                                                .isEmpty
                                        ? 40.0
                                        : 65.0,
                                width: screenWidth * 0.23,
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: 2),
                                  child: Material(
                                    shadowColor: Colors.white,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(3)),
                                    child: TextFormField(
                                      onChanged: (_) => clearValidationErrors(),
                                      controller: IntermediateContactName,
                                      decoration: InputDecoration(
                                        hintText: 'Contact Name',
                                        hintStyle:
                                            GoogleFonts.poppins(fontSize: 13),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(3),
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      validator: (value) {
                                        setState(() {
                                          _intermediateContactNameHasError =
                                              validateString(value);
                                        });
                                        return _intermediateContactNameHasError;
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: 10.0),
                              child: Text("Emaill Id",
                                  style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: Color.fromRGBO(25, 26, 25, 1))),
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: 8.0),
                              child: SizedBox(
                                height: _intermediateEmailIdHasError == null ||
                                        _intermediateEmailIdHasError!.isEmpty
                                    ? 40.0
                                    : 65.0,
                                width: screenWidth * 0.23,
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: 2),
                                  child: Material(
                                    shadowColor: Colors.white,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(3)),
                                    child: TextFormField(
                                      onChanged: (_) => clearValidationErrors(),
                                      controller: IntermediateEmailId,
                                      decoration: InputDecoration(
                                        hintText: 'Email Id',
                                        hintStyle:
                                            GoogleFonts.poppins(fontSize: 13),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(3),
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      validator: (value) {
                                        setState(() {
                                          _intermediateEmailIdHasError =
                                              validateEmail(value);
                                        });
                                        return _intermediateEmailIdHasError;
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: 10.0),
                              child: Text("Phone Number",
                                  style: GoogleFonts.poppins(
                                      fontSize: 14,
                                      color: Color.fromRGBO(25, 26, 25, 1))),
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: 8.0),
                              child: SizedBox(
                                height: _intermediatePhoneNumberError == null ||
                                        _intermediatePhoneNumberError!.isEmpty
                                    ? 40.0
                                    : 65.0,
                                width: screenWidth * 0.23,
                                child: Padding(
                                  padding: EdgeInsets.only(bottom: 2),
                                  child: Material(
                                    shadowColor: Colors.white,
                                    borderRadius:
                                        BorderRadius.all(Radius.circular(3)),
                                    child: TextFormField(
                                      inputFormatters: [
                                        FilteringTextInputFormatter
                                            .digitsOnly // Allow only numeric input
                                      ],
                                      controller: IntermediatePhoneNumber,
                                      onChanged: (_) => clearValidationErrors(),
                                      decoration: InputDecoration(
                                        hintText: 'Phone Number',
                                        hintStyle:
                                            GoogleFonts.poppins(fontSize: 13),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.all(
                                            Radius.circular(3),
                                          ),
                                          borderSide: BorderSide(
                                            color: Colors.white,
                                          ),
                                        ),
                                      ),
                                      validator: (value) {
                                        setState(() {
                                          _intermediatePhoneNumberError =
                                              validatePhoneNumber(value);
                                        });
                                        return _intermediatePhoneNumberError;
                                      },
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: 8.0),
                              child: SizedBox(
                                height: 70.0,
                                width: 300.0,
                              ),
                            ),
                            Padding(
                              padding: EdgeInsets.only(top: 8.0),
                              child: SizedBox(
                                height: 70.0,
                                width: screenWidth * 0.23,
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
