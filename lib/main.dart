import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'cubit/bmi_cubit.dart';
import 'states/bmi_state.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Калькулятор ИМТ с Cubit',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: BlocProvider(
        create: (context) => BmiCubit(),
        child: const HomeScreen(),
      ),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _weightController = TextEditingController();
  final _heightController = TextEditingController();
  bool _agreementChecked = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Калькулятор ИМТ с Cubit - Мальцева Е.С.'),
        backgroundColor: Colors.blue,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<BmiCubit>().reset();
              _weightController.clear();
              _heightController.clear();
              setState(() {
                _agreementChecked = false;
              });
            },
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // Форма ввода
            _buildInputForm(),
            const SizedBox(height: 20),
            
            // Отображение состояния
            Expanded(
              child: BlocBuilder<BmiCubit, BmiState>(
                builder: (context, state) {
                  return _buildStateContent(state);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInputForm() {
    return Column(
      children: [
        TextFormField(
          controller: _weightController,
          decoration: const InputDecoration(
            labelText: 'Вес (кг)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.monitor_weight),
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _heightController,
          decoration: const InputDecoration(
            labelText: 'Рост (см)',
            border: OutlineInputBorder(),
            prefixIcon: Icon(Icons.height),
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 16),
        CheckboxListTile(
          title: const Text('Согласен на обработку персональных данных'),
          value: _agreementChecked,
          onChanged: (bool? value) {
            setState(() {
              _agreementChecked = value ?? false;
            });
          },
          controlAffinity: ListTileControlAffinity.leading,
        ),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _agreementChecked ? _calculateBMI : null,
          child: const Text('Рассчитать ИМТ'),
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
          ),
        ),
      ],
    );
  }

  Widget _buildStateContent(BmiState state) {
    if (state is BmiInitial) {
      return const Center(
        child: Text(
          'Введите данные для расчета ИМТ',
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
      );
    } else if (state is BmiCalculating) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Вычисляем ИМТ...'),
          ],
        ),
      );
    } else if (state is BmiCalculated) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text(
              'Результат расчета:',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            Text(
              state.bmi.toStringAsFixed(2),
              style: TextStyle(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                color: state.categoryColor,
              ),
            ),
            const SizedBox(height: 20),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: state.categoryColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: state.categoryColor),
              ),
              child: Text(
                state.category,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: state.categoryColor,
                ),
              ),
            ),
            const SizedBox(height: 30),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Text(
                      'Введенные данные:',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Text('Вес: ${state.weight} кг'),
                    Text('Рост: ${state.height} см'),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
    } else if (state is BmiError) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error, color: Colors.red, size: 64),
            const SizedBox(height: 16),
            Text(
              state.message,
              style: const TextStyle(fontSize: 18, color: Colors.red),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    } else {
      return const Center(
        child: Text('Неизвестное состояние'),
      );
    }
  }

  void _calculateBMI() {
    final weight = double.tryParse(_weightController.text);
    final height = double.tryParse(_heightController.text);

    if (weight == null || height == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Введите корректные числовые значения'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    context.read<BmiCubit>().calculateBMI(weight, height);
  }

  @override
  void dispose() {
    _weightController.dispose();
    _heightController.dispose();
    super.dispose();
  }
}