import 'package:flutter/material.dart';
import '../utils/constants.dart';
import '../utils/validators.dart';

class MeasurementInput extends StatelessWidget {
  final String title;
  final Map<String, TextEditingController> measurements;
  final bool isReadOnly;
  
  const MeasurementInput({
    Key? key,
    required this.title,
    required this.measurements,
    this.isReadOnly = false,
  }) : super(key: key);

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
            color: AppColors.primary,
          ),
        ),
        SizedBox(height: 12),
        _buildMeasurementGrid(),
      ],
    );
  }
  
  Widget _buildMeasurementGrid() {
    final measurementEntries = measurements.entries.toList();
    
    return Column(
      children: [
        for (int i = 0; i < measurementEntries.length; i += 2)
          Padding(
            padding: EdgeInsets.only(bottom: 16),
            child: Row(
              children: [
                Expanded(
                  child: _buildMeasurementField(
                    measurementEntries[i].key,
                    measurementEntries[i].value,
                  ),
                ),
                if (i + 1 < measurementEntries.length) ..[
                  SizedBox(width: 16),
                  Expanded(
                    child: _buildMeasurementField(
                      measurementEntries[i + 1].key,
                      measurementEntries[i + 1].value,
                    ),
                  ),
                ] else
                  Expanded(child: SizedBox()),
              ],
            ),
          ),
      ],
    );
  }
  
  Widget _buildMeasurementField(String label, TextEditingController controller) {
    return TextFormField(
      controller: controller,
      readOnly: isReadOnly,
      keyboardType: TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        labelText: label,
        suffixText: 'in',
        filled: true,
        fillColor: isReadOnly ? Colors.grey.shade100 : Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
        contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        labelStyle: TextStyle(
          fontSize: 12,
          color: AppColors.secondary,
        ),
      ),
      style: TextStyle(
        fontSize: 14,
        color: isReadOnly ? AppColors.secondary : AppColors.dark,
      ),
      validator: (value) => Validators.validateMeasurement(value, label),
    );
  }
}