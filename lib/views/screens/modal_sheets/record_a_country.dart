import 'package:flutter/material.dart';
import 'package:wanderlink/views/screens/modal_sheets/record_country.dart';

import '../../base/country_widget.dart';
import 'country_picker.dart';

class RecordACountry extends StatefulWidget {
  final void Function(String) onSubmit;
  const RecordACountry({super.key, required this.onSubmit});

  @override
  State<RecordACountry> createState() => _RecordACountryState();
}

class _RecordACountryState extends State<RecordACountry> {
  String? selectedCountry;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 30, left: 24, right: 24),
      child: Column(
        children: [
          Text(
            "RECORD A NEW COUNTRY",
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 13,
              color: Color(0xff0289F2),
            ),
          ),
          if (selectedCountry == null)
            Padding(
              padding: const EdgeInsets.only(top: 24),
              child: CountryPicker(
                onSubmit: (country) {
                  setState(() {
                    selectedCountry = country;
                  });
                },
              ),
            ),
          if (selectedCountry != null)
            Padding(
              padding: const EdgeInsets.only(top: 8, bottom: 20),
              child: CountryWidget(
                countryCode: selectedCountry!,
                isSelected: false,
                showShadow: true,
              ),
            ),
          if (selectedCountry != null)
            RecordCountry(
              selectedCountry: selectedCountry,
              onSubmit: () {
                widget.onSubmit(selectedCountry!);
              },
            ),
        ],
      ),
    );
  }
}