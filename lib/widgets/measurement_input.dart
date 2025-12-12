import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';

class MeasurementInput extends StatelessWidget {
  final String title;
  final Map<String, TextEditingController> measurements;
  
  MeasurementInput({
    required this.title,
    required this.measurements,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: AppColors.dark,
          ),
        ),
        SizedBox(height: 12),
        GridView.builder(
          shrinkWrap: true,
          physics: NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 3,
          ),
          itemCount: measurements.length,
          itemBuilder: (context, index) {
            String key = measurements.keys.elementAt(index);
            TextEditingController controller = measurements[key]!;
            
            return TextFormField(
              controller: controller,
              decoration: InputDecoration(
                labelText: key,
                suffixText: 'in',
                contentPadding: EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
              ),
              keyboardType: TextInputType.numberWithOptions(decimal: true),
              validator: (value) {
                if (value != null && value.isNotEmpty) {
                  return Validators.validateNumeric(value, key);
                }
                return null;
              },
            );
          },
        ),
      ],
    );
  }
}