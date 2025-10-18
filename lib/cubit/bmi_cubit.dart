import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter/material.dart';
import '../states/bmi_state.dart';

class BmiCubit extends Cubit<BmiState> {
  BmiCubit() : super(const BmiInitial());

  void calculateBMI(double weight, double height) {
    emit(const BmiCalculating());

    Future.delayed(const Duration(milliseconds: 500), () {
      try {
        if (weight <= 0 || height <= 0) {
          emit(const BmiError('Вес и рост должны быть больше 0'));
          return;
        }

        double heightInMeters = height / 100;
        double bmi = weight / (heightInMeters * heightInMeters);

        String category = _getBMICategory(bmi);
        Color categoryColor = _getBMIColor(bmi);

        emit(BmiCalculated(
          bmi: bmi,
          category: category,
          categoryColor: categoryColor,
          weight: weight,
          height: height,
        ));
      } catch (e) {
        emit(BmiError('Ошибка расчета: $e'));
      }
    });
  }

  void reset() {
    emit(const BmiInitial());
  }

  String _getBMICategory(double bmi) {
    if (bmi < 18.5) return 'Недостаточный вес';
    if (bmi < 25) return 'Нормальный вес';
    if (bmi < 30) return 'Избыточный вес';
    return 'Ожирение';
  }

  Color _getBMIColor(double bmi) {
    if (bmi < 18.5) return Colors.orange;
    if (bmi < 25) return Colors.green;
    if (bmi < 30) return Colors.yellow[700]!;
    return Colors.red;
  }
}