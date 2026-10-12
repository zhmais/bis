import 'dart:async';

import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/methods/get_analitics.dart';
import 'package:bis/shared/settings.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../shared/models/representatives.dart';

/// Sample ordinal data type.
class OrdinalAnalitics {
  final String title;
  final int value;

  OrdinalAnalitics(this.title, this.value);
}

class AnaliticsController {
  final _streamController = StreamController<List<AnaliticsResponse>?>();
  Stream<List<AnaliticsResponse>?> get stream => _streamController.stream;

  final initDateController = TextEditingController();
  final finalDateController = TextEditingController();
  final initDateComparativeController = TextEditingController();
  final finalDateComparativeController = TextEditingController();
  final representativeController = TextEditingController();

  DateTime? initDate;
  DateTime? finalDate;
  DateTime? initDateComparative;
  DateTime? finalDateComparative;
  Representatives? representative;

  double _total = 0;
  double get total => _total;
  double _totalComparative = 0;
  double get totalComparative => _totalComparative;

  double _quant = 0;
  double get quant => _quant;
  double _quantComparative = 0;
  double get quantComparative => _quantComparative;

  final myVars = Settings();

  void init() async {
    //Get date now
    DateTime now = DateTime.now();
    String date = DateFormat('yyyy-MM-dd').format(now);

    //Representante
    representative = new Representatives(idRep: Settings.instance.representativeId, name: Settings.instance.representativeName);
    representativeController.text = representative!.name ?? '';

    //Data inicial
    now = DateTime(now.year, now.month - 0, 1);
    date = DateFormat('yyyy-MM-dd').format(now);
    initDate = DateTime.parse(date);
    initDateController.text = DateFormat('dd/MM/yyyy').format(initDate!);

    //Data final
    now = DateTime.now();
    date = DateFormat('yyyy-MM-dd').format(now);
    finalDate = DateTime.parse(date);
    finalDateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());

    //Data inicial comparative
    now = DateTime(now.year, now.month - 1, 1);
    date = DateFormat('yyyy-MM-dd').format(now);
    initDateComparative = DateTime.parse(date);
    initDateComparativeController.text = DateFormat('dd/MM/yyyy').format(initDateComparative!);

    //Data final comparative
    now = DateTime(now.year, now.month + 1, 0);
    date = DateFormat('yyyy-MM-dd').format(now);
    finalDateComparative = DateTime.parse(date);
    finalDateComparativeController.text = DateFormat('dd/MM/yyyy').format(finalDateComparative!);

    search();
  }

  Future<void> search() async {
    _streamController.sink.add(null);
    final representativeId = representative?.idRep ?? await Settings.instance.ensureRepresentativeId();
    representative = Representatives(idRep: representativeId, name: representative?.name ?? Settings.instance.representativeName);
    representativeController.text = representative!.name ?? '';
    final result = await AppApi.instance.getAnalitics(initDate: initDate, finalDate: finalDate, representative: representativeId);
    final resultComparative = await AppApi.instance.getAnalitics(initDate: initDateComparative, finalDate: finalDateComparative, representative: representativeId);

    _total = result.orders.fold(0, (previousValue, element) => previousValue += element.total ?? 0.0);
    _quant = result.orders.fold(0, (previousValue, element) => previousValue += element.totalPositive ?? 0.0);

    _totalComparative = resultComparative.orders.fold(0, (previousValue, element) => previousValue += element.total ?? 0.0);
    _quantComparative = resultComparative.orders.fold(0, (previousValue, element) => previousValue += element.totalPositive ?? 0.0);

    //Resultados
    _streamController.sink.add(result.statusCode == 200 ? result.orders : []);

    //Comparativos
    _streamController.sink.add(resultComparative.statusCode == 200 ? resultComparative.orders : []);
  }

  //Datas normais
  Future<void> setInitialDate(BuildContext context) async {
    final datePicked = await pickDate(context, initDate);
    if (datePicked == null) return;

    initDate = datePicked;
    initDateController.text = DateFormat('dd/MM/yyyy').format(initDate!);
    search();
  }

  void clearInitialDate() {
    initDate = null;
    initDateController.text = '';
    search();
  }

  Future<void> setFinalDate(BuildContext context) async {
    final datePicked = await pickDate(context, finalDate);
    if (datePicked == null) return;

    finalDate = datePicked;
    finalDateController.text = DateFormat('dd/MM/yyyy').format(finalDate!);
    search();
  }

  void clearFinalDate() {
    finalDate = null;
    finalDateController.text = '';
    search();
  }

  //Datas comparativo
  Future<void> setInitialComparativeDate(BuildContext context) async {
    final datePicked = await pickDate(context, initDateComparative);
    if (datePicked == null) return;

    initDateComparative = datePicked;
    initDateComparativeController.text = DateFormat('dd/MM/yyyy').format(initDateComparative!);
    search();
  }

  void clearInitialComparativeDate() {
    initDateComparative = null;
    initDateComparativeController.text = '';
    search();
  }

  Future<void> setFinalComparativeDate(BuildContext context) async {
    final datePicked = await pickDate(context, finalDateComparative);
    if (datePicked == null) return;

    finalDateComparative = datePicked;
    finalDateComparativeController.text = DateFormat('dd/MM/yyyy').format(finalDateComparative!);
    search();
  }

  void clearFinalComparativeDate() {
    finalDateComparative = null;
    finalDateComparativeController.text = '';
    search();
  }

  Future<DateTime?> pickDate(BuildContext context, DateTime? initialDate) async {
    return await showDatePicker(
      context: context,
      initialDate: initialDate ?? DateTime.now(),
      firstDate: firstDate,
      cancelText: '❌ CANCELAR',
      confirmText: '✅ OK',
      lastDate: lastDate,
      locale: const Locale('pt', 'BR'),
    );
  }

  DateTime get firstDate => DateTime(DateTime.now().year - 10, 1, 1);
  DateTime get lastDate => DateTime(DateTime.now().year + 2, 1, 1);

  Future<void> searchRepresentantive(BuildContext context) async {
    final result = await Navigator.pushNamed(context, '/search_representative') as Representatives?;
    if (result == null) return;

    representative = result;
    representativeController.text = representative!.name ?? '';
    search();
  }

  void clearRepresentative() {
    representative = new Representatives(idRep: Settings.instance.representativeId, name: Settings.instance.representativeName);
    representativeController.text = representative!.name ?? '';
    search();
  }

  closeStream() => _streamController.close();
}
