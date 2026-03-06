import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VisibilityDropdown extends StatelessWidget {
  final RxString selectedVisibility;

  const VisibilityDropdown({
    Key? key,
    required this.selectedVisibility,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Obx(() => DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: selectedVisibility.value,
          icon: const Icon(Icons.arrow_drop_down, size: 20, color: Colors.black54),
          isDense: true,
          style: const TextStyle(fontSize: 13, color: Colors.black87, fontWeight: FontWeight.w500),
          onChanged: (String? newValue) {
            if (newValue != null) {
              selectedVisibility.value = newValue;
            }
          },
          items: <String>['Public', 'Friends', 'Only Me']
              .map<DropdownMenuItem<String>>((String value) {
            return DropdownMenuItem<String>(
              value: value,
              child: Row(
                children: [
                  Icon(
                    value == 'Public' ? Icons.public : 
                    value == 'Friends' ? Icons.group : Icons.lock,
                    size: 16,
                    color: Colors.blueGrey,
                  ),
                  const SizedBox(width: 6),
                  Text(value),
                ],
              ),
            );
          }).toList(),
        ),
      )),
    );
  }
}
