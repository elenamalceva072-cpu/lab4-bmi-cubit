import 'package:flutter/material.dart';

@immutable
abstract class BmiState {
  const BmiState();
}

class BmiInitial extends BmiState {
  const BmiInitial();
}

class BmiCalculating extends BmiState {
  const BmiCalculating();
}

class BmiCalculated extends BmiState {
  final double bmi;
  final String category;
  final Color categoryColor;
  final double weight;
  final double height;

  const BmiCalculated({
    required this.bmi,
    required this.category,
    required this.categoryColor,
    required this.weight,
    required this.height,
  });
}

class BmiError extends BmiState {
  final String message;

  const BmiError(this.message);
}