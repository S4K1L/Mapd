import 'dart:io';
import 'package:country_code_picker/country_code_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_inner_shadow/flutter_inner_shadow.dart';
import 'package:get/get.dart';
import 'package:wanderlink/controllers/user_controller.dart';
import 'package:wanderlink/utils/app_constants.dart';
import 'package:wanderlink/utils/app_icons.dart';
import 'package:wanderlink/utils/custom_svg.dart';
import 'package:wanderlink/utils/formatter.dart';
import 'package:wanderlink/views/base/custom_button.dart';
import 'package:wanderlink/views/base/custom_modal_sheet.dart';
import 'package:wanderlink/views/base/custom_scaffold.dart';
import 'package:wanderlink/views/base/custom_switch.dart';
import 'package:wanderlink/views/base/profile_picture.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter_contacts/flutter_contacts.dart';
import 'package:wanderlink/views/screens/modal_sheets/country_picker.dart';
import 'package:wanderlink/views/screens/modal_sheets/create_username.dart';
import 'package:wanderlink/views/screens/modal_sheets/custom_date_picker.dart';

class CreateProfile extends StatefulWidget {
  final bool editProfile;
  final String? email;
  final String? siginMethod;
  const CreateProfile({
    super.key,
    this.editProfile = false,
    this.email,
    this.siginMethod,
  });

  @override
  State<CreateProfile> createState() => _CreateProfileState();
}

class _CreateProfileState extends State<CreateProfile> {
  final UserController controller = Get.find<UserController>();
  final TextEditingController nameController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();

  Widget? overlay;
  File? _image;
  bool publicProfile = false;
  bool connectContacts = false;
  String? selectedPhoneCode;

  String? countryFrom;
  String? livesIn;
  DateTime? birthDate;
  String? userName;
  String? lockEmail;

  @override
  void initState() {
    super.initState();
    controller.getInfo();
    if (widget.editProfile == true) {
      isEditProfile();
    }
  }

  void isEditProfile() {
    nameController.value = TextEditingValue(
      text: controller.userInfo.value!.fullName,
    );
    usernameController.value = TextEditingValue(
      text: controller.userInfo.value!.username,
    );

    String phone = controller.userInfo.value!.phone;
    String modifiedPhone = removeCountryCode(phone);
    phoneController.value = TextEditingValue(text: modifiedPhone);
    String extractedCountryCode = _extractCountryCode(phone);

    setState(() {
      selectedPhoneCode = "+$extractedCountryCode";
    });

    countryFrom = controller.userInfo.value!.country;
    livesIn = controller.userInfo.value!.livesIn;
    publicProfile = controller.userInfo.value!.publicProfile;
    lockEmail = controller.userInfo.value!.email;

    if (controller.userInfo.value!.dob.isNotEmpty) {
      birthDate = DateTime.tryParse(controller.userInfo.value!.dob);
    } else {
      birthDate = null;
    }
  }

  String _extractCountryCode(String phone) {
  RegExp regExp = RegExp(r"^\+(\d+)");

  Match? match = regExp.firstMatch(phone);
  
  if (match != null) {
    debugPrint("Code: ${match.group(1)!}");
    return match.group(1)!;
  }
  return '';
}


  String removeCountryCode(String phoneNumber) {
  String countryCode = _extractCountryCode(phoneNumber);

  if (countryCode.isNotEmpty) {
    String phoneWithoutCountryCode = phoneNumber.replaceFirst('+$countryCode', '');
    return phoneWithoutCountryCode.split(' ').last;
  }
  return phoneNumber;
}



  void clearOverlay() {
    setState(() {
      overlay = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return CustomModalSheet(
      overlay: overlay,
      showModal: overlay != null,
      onTapOutside: clearOverlay,
      child: CustomScaffold(
        hasNavbar: false,
        title: widget.editProfile ? "Edit Profile" : "Create your profile",
        children: [
          Row(
            children: [
              const SizedBox(width: 28),
              ProfilePicture(
                image: controller.getImageUrl(),
                imageFile: _image,
                size: 70,
                isEditable: true,
                imagePickerCallback: (File image) {
                  setState(() {
                    _image = image;
                  });
                  debugPrint("====>Image: $_image");
                },
              ),
              Spacer(),
              if (widget.editProfile || widget.siginMethod != null)
                InnerShadow(
                  shadows: [
                    BoxShadow(
                      offset: Offset(0, -4),
                      color: Color.fromARGB(33, 99, 190, 122),
                    ),
                  ],
                  child: Padding(
                    padding: const EdgeInsets.all(5.0),
                    child: Container(
                      width: 146,
                      height: 68,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        boxShadow: [
                          BoxShadow(
                            offset: Offset(3, 5),
                            color: Colors.black.withAlpha((13 * 2.55).toInt()),
                          ),
                        ],
                      ),
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Column(
                          children: [
                            Row(
                              children: [
                                Text(
                                  "Connected to:",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    fontSize: 11,
                                    color: Color(0xff273430),
                                  ),
                                ),
                                const SizedBox(width: 10),
                                CustomSvg(
                                  asset: widget.siginMethod == "apple"
                                      ? AppIcons.apple
                                      : AppIcons.google,
                                ),
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              widget.editProfile
                                  ? lockEmail ?? "Loading.."
                                  : widget.email ?? "Loading..",
                              style: TextStyle(
                                fontFamily: "roboto",
                                fontSize: 10,
                                fontWeight: FontWeight.w300,
                                color: Color(0xff949494),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              const SizedBox(width: 28),
            ],
          ),
          const SizedBox(height: 50),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    offset: Offset(0, 4),
                    blurRadius: 10,
                    color: Colors.black12,
                  ),
                ],
              ),
              child: Column(
                children: [
                  Row(
                    children: [
                      Text(
                        "Name",
                        style: TextStyle(
                          fontFamily: "ROBOTO",
                          fontWeight: FontWeight.w500,
                          color: Color(0x4d000000),
                        ),
                      ),
                      Expanded(
                        child: TextField(
                          controller: nameController,
                          showCursor: false,
                          textDirection: TextDirection.rtl,
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                            color: Color(0xff273430),
                          ),
                          cursorColor: Color(0xff273430),
                          decoration: InputDecoration(border: InputBorder.none),
                        ),
                      ),
                    ],
                  ),
                  Container(
                    width: double.infinity,
                    height: 1,
                    decoration: BoxDecoration(color: Color(0x80c4c4c4)),
                  ),
                  SizedBox(
                    height: 48,
                    child: Row(
                      children: [
                        Text(
                          "Email",
                          style: TextStyle(
                            fontFamily: "ROBOTO",
                            fontWeight: FontWeight.w500,
                            color: Color(0x4d000000),
                          ),
                        ),
                        Spacer(),
                        Text(
                          widget.editProfile
                              ? lockEmail ?? "Loading.."
                              : widget.email ?? "Loading..",
                          style: TextStyle(
                            fontWeight: FontWeight.w500,
                            fontSize: 13,
                            color: Color(0xff273430),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: 1,
                    decoration: BoxDecoration(color: Color(0x80c4c4c4)),
                  ),
                  SizedBox(
                    height: 48,
                    child: Row(
                      children: [
                        Text(
                          "Phone Number",
                          style: TextStyle(
                            fontFamily: "ROBOTO",
                            fontWeight: FontWeight.w500,
                            color: Color(0x4d000000),
                          ),
                        ),
                        CountryCodePicker(
                          showFlag: false,
                          showFlagDialog: true,
                          headerText: "Pick a country",
                          initialSelection: selectedPhoneCode,
                          onChanged: (code) {
                            setState(() {
                              selectedPhoneCode = code.dialCode;
                            });
                          },
                          padding: EdgeInsetsGeometry.only(),
                          pickerStyle: PickerStyle.bottomSheet,
                          dialogSize: Size(
                            double.infinity,
                            MediaQuery.of(context).size.height / 2,
                          ),
                          boxDecoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(50),
                            color: Colors.white,
                            border: Border.all(
                              color: Colors.black.withAlpha((8 * 2.55).toInt()),
                            ),
                          ),
                          textStyle: TextStyle(
                            fontSize: 13,
                            color: Color(0xff273430),
                            height: 1,
                          ),
                          dialogTextStyle: TextStyle(
                            fontSize: 13,
                            color: Color(0xff273430),
                            height: 1,
                          ),
                          searchDecoration: InputDecoration(
                            border: InputBorder.none,
                            hintText: "Search a country",
                            hintStyle: TextStyle(
                              fontSize: 14,
                              color: Color(0xffACACAC),
                            ),
                          ),
                          comparator: (a, b) {
                            final ad =
                                int.tryParse(a.dialCode!.replaceAll('+', '')) ??
                                0;
                            final bd =
                                int.tryParse(b.dialCode!.replaceAll('+', '')) ??
                                0;
                            final byDial = ad.compareTo(bd);
                            if (byDial != 0) return byDial;
                            // tie-breaker so +1 countries are grouped deterministically
                            return (a.name ?? a.code)!.compareTo(
                              b.name ?? b.code!,
                            );
                          },
                        ),
                        Transform.translate(
                          offset: Offset(-7, 0),
                          child: CustomSvg(
                            asset: AppIcons.arrowDown,
                            width: 10,
                            height: 4,
                          ),
                        ),
                        Container(
                          height: 24,
                          width: 1,
                          decoration: BoxDecoration(color: Color(0x80c4c4c4)),
                        ),
                        Expanded(
                          child: TextField(
                            controller: phoneController,
                            showCursor: false,
                            textDirection: TextDirection.rtl,
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                              color: Color(0xff273430),
                            ),
                            cursorColor: Color(0xff273430),
                            decoration: InputDecoration(
                              border: InputBorder.none,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: 1,
                    decoration: BoxDecoration(color: Color(0x80c4c4c4)),
                  ),
                  InkWell(
                    onTap: () async {
                      setState(() {
                        overlay = CustomDatePicker(
                          initial: birthDate,
                          onSubmit: (date) {
                            setState(() {
                              birthDate = date;
                              overlay = null;
                            });
                          },
                        );
                      });
                    },
                    child: SizedBox(
                      height: 48,
                      child: Row(
                        children: [
                          Text(
                            "Date of birth",
                            style: TextStyle(
                              fontFamily: "ROBOTO",
                              fontWeight: FontWeight.w500,
                              color: Color(0x4d000000),
                            ),
                          ),
                          Spacer(),
                          Text(
                            birthDate == null
                                ? ""
                                : Formatter.dateFormatter(birthDate!),
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                              color: Color(0xff273430),
                            ),
                          ),
                          const SizedBox(width: 16),
                          CustomSvg(asset: AppIcons.arrowDown),
                          const SizedBox(width: 16),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: 1,
                    decoration: BoxDecoration(color: Color(0x80c4c4c4)),
                  ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        overlay = Column(
                          children: [
                            const SizedBox(height: 38),
                            Text(
                              "Country From",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 26),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: CountryPicker(
                                current: countryFrom,
                                onSubmit: (p0) {
                                  debugPrint("Country Code:=========>$p0");
                                  setState(() {
                                    countryFrom = p0;
                                    overlay = null;
                                  });
                                },
                              ),
                            ),
                          ],
                        );
                      });
                    },
                    child: SizedBox(
                      height: 48,
                      child: Row(
                        children: [
                          Text(
                            "Country from",
                            style: TextStyle(
                              fontFamily: "ROBOTO",
                              fontWeight: FontWeight.w500,
                              color: Color(0x4d000000),
                            ),
                          ),
                          Spacer(),
                          Text(
                            AppConstants.countryNames[countryFrom] ?? "",
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                              color: Color(0xff273430),
                            ),
                          ),
                          const SizedBox(width: 16),
                          CustomSvg(asset: AppIcons.arrowDown),
                          const SizedBox(width: 16),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: 1,
                    decoration: BoxDecoration(color: Color(0x80c4c4c4)),
                  ),
                  InkWell(
                    onTap: () {
                      setState(() {
                        overlay = Column(
                          children: [
                            const SizedBox(height: 38),
                            Text(
                              "Lives In",
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 26),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 24,
                              ),
                              child: CountryPicker(
                                current: livesIn,
                                onSubmit: (p0) {
                                  debugPrint("Country Code:=========>$p0");
                                  setState(() {
                                    livesIn = p0;
                                    overlay = null;
                                  });
                                },
                              ),
                            ),
                          ],
                        );
                      });
                    },
                    child: SizedBox(
                      height: 48,
                      child: Row(
                        children: [
                          Text(
                            "Lives in",
                            style: TextStyle(
                              fontFamily: "ROBOTO",
                              fontWeight: FontWeight.w500,
                              color: Color(0x4d000000),
                            ),
                          ),
                          Spacer(),
                          Text(
                            AppConstants.countryNames[livesIn] ?? "",
                            style: TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 13,
                              color: Color(0xff273430),
                            ),
                          ),
                          const SizedBox(width: 16),
                          CustomSvg(asset: AppIcons.arrowDown),
                          const SizedBox(width: 16),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    width: double.infinity,
                    height: 1,
                    decoration: BoxDecoration(color: Color(0x80c4c4c4)),
                  ),
                  SizedBox(
                    height: 48,
                    child: Row(
                      children: [
                        Text(
                          "Public profile",
                          style: TextStyle(
                            fontFamily: "ROBOTO",
                            fontWeight: FontWeight.w500,
                            color: Color(0x4d000000),
                          ),
                        ),
                        Spacer(),
                        CustomSwitch(
                          value: publicProfile,
                          onChange: () {
                            setState(() {
                              publicProfile = !publicProfile;
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                  if (!widget.editProfile)
                    Container(
                      width: double.infinity,
                      height: 1,
                      decoration: BoxDecoration(color: Color(0x80c4c4c4)),
                    ),
                  if (!widget.editProfile)
                    SizedBox(
                      height: 48,
                      child: Row(
                        children: [
                          Text(
                            "Connect your contacts",
                            style: TextStyle(
                              fontFamily: "ROBOTO",
                              fontWeight: FontWeight.w500,
                              color: Color(0x4d000000),
                            ),
                          ),
                          Spacer(),
                          CustomSwitch(
                            value: connectContacts,
                            onChange: () {
                              if (!connectContacts) {
                                setState(() {
                                  connectContacts = true;
                                });
                              }
                              getContacts().then((val) async {
                                await Future.delayed(
                                  Duration(milliseconds: 200),
                                );
                                setState(() {
                                  connectContacts = val;
                                });
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 56),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 60),
            child: Obx(
              () => CustomButton(
                isLoading: controller.isLoading.value,
                text: "Save",
                onTap: () async {
                  if (!widget.editProfile && userName == null) {
                    // Validate required fields
                    if (_image == null) {
                      Get.snackbar(
                        "Missing Field",
                        "Please select a profile picture.",
                      );
                      return;
                    }
                    if (countryFrom == null) {
                      Get.snackbar(
                        "Missing Field",
                        "Please select your country.",
                      );
                      return;
                    }
                    if (livesIn == null) {
                      Get.snackbar(
                        "Missing Field",
                        "Please select where you live.",
                      );
                      return;
                    }

                    setState(() {
                      overlay = CreateUsername(
                        onSubmit: (p0) async {
                          setState(() {
                            userName = p0;
                          });
                        },
                        email: widget.email!,
                        name: nameController.text,
                        image: _image!,
                        phone:
                            selectedPhoneCode != null &&
                                phoneController.text.isNotEmpty
                            ? "${selectedPhoneCode!} ${phoneController.text}"
                            : phoneController.text,
                        livesIn: livesIn!,
                        birthDate: birthDate,
                        countryFrom: countryFrom!,
                        publicProfile: publicProfile,
                        connectContacts: connectContacts,
                      );
                    });
                  } else {
                    // Build payload for update
                    Map<String, dynamic> payload = {
                      "email": widget.email,
                      "full_name": nameController.text,
                      "username":
                          controller.userInfo.value?.username ?? userName,
                      "phone":
                          selectedPhoneCode != null &&
                              phoneController.text.isNotEmpty
                          ? "${selectedPhoneCode!} ${phoneController.text}"
                          : phoneController.text,
                      "dob": birthDate != null
                          ? "${birthDate!.year.toString().padLeft(4, '0')}-"
                                "${birthDate!.month.toString().padLeft(2, '0')}-"
                                "${birthDate!.day.toString().padLeft(2, '0')}"
                          : null,
                      "country": countryFrom,
                      "lives_in": livesIn,
                      "public_profile": publicProfile,
                      "connect_contacts":
                          controller.userInfo.value?.connectContacts ?? false,
                    };

                    if (_image != null) {
                      payload["profile_pic"] = _image;
                    }

                    await Get.find<UserController>().updateInfo(payload);
                    controller.getInfo();
                    Get.back();
                  }
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> getContacts() async {
    var permission = await Permission.contacts.status;
    if (permission.isGranted) {
      return await fetchContacts();
    } else if (permission.isDenied) {
      var result = await Permission.contacts.request();
      if (result.isGranted) {
        return await fetchContacts();
      } else {
        Get.snackbar(
          "Error Occurred",
          "Permission denied, cannot access contacts.",
        );
        return false;
      }
    }
    return false;
  }

  Future<bool> fetchContacts() async {
    try {
      if (await FlutterContacts.requestPermission()) {
        List<Contact> contacts = await FlutterContacts.getContacts();

        String names = "";
        for (var contact in contacts) {
          names = names + ("Contact: ${contact.displayName}; ");
        }
        return true;
      } else {
        return false;
      }
    } catch (e) {
      debugPrint("Error fetching contacts: $e");

      return false;
    }
  }
}
