import 'dart:async';

import 'package:bis/apis/app/app_api.dart';
import 'package:bis/apis/app/methods/get_goals.dart';
import 'package:bis/shared/settings.dart';
import 'package:bis/shared/widgets/sort_option_bar/sort_option_bar.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../shared/models/representatives.dart';

enum GoalsSortOption {
  dateDesc,
  dateAsc,
  percentDesc,
  percentAsc,
  valueDesc,
  nameAsc,
}

extension GoalsSortOptionLabel on GoalsSortOption {
  String get label {
    switch (this) {
      case GoalsSortOption.dateDesc:
        return 'Data mais recente';
      case GoalsSortOption.dateAsc:
        return 'Data mais antiga';
      case GoalsSortOption.percentDesc:
        return 'Maior percentual';
      case GoalsSortOption.percentAsc:
        return 'Menor percentual';
      case GoalsSortOption.valueDesc:
        return 'Maior valor realizado';
      case GoalsSortOption.nameAsc:
        return 'Representante A–Z';
    }
  }
}

class GoalsController {
  final _streamController = StreamController<List<GoalsResponse>?>();
  Stream<List<GoalsResponse>?> get stream => _streamController.stream;

  final initDateController = TextEditingController();
  final finalDateController = TextEditingController();
  final representativeController = TextEditingController();

  DateTime? initDate;
  DateTime? finalDate;
  Representatives? representative;
  GoalsSortOption sortOption = GoalsSortOption.dateDesc;
  List<GoalsResponse> _resultsList = [];

  int _results = 0;
  int get results => _results;

  double _totalGross = 0;
  double get totalGross => _totalGross;

  double _total = 0;
  double get total => _total;

  final myVars = Settings();

  void init() async {
    //Get date now
    DateTime now = DateTime.now();
    String date = '';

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

    search();
  }

  Future<void> search() async {
    _streamController.sink.add(null);
    final representativeId = representative?.idRep ?? await Settings.instance.ensureRepresentativeId();
    representative = Representatives(idRep: representativeId, name: representative?.name ?? Settings.instance.representativeName);
    representativeController.text = representative!.name ?? '';
    final result = await AppApi.instance.getGoals(initDate: initDate, finalDate: finalDate, representative: representativeId);

    _resultsList = result.statusCode == 200 ? result.orders : [];
    _results = _resultsList.length;
    _totalGross = _resultsList.fold(0, (previousValue, element) => previousValue += element.valueForeseen ?? 0.0);
    _total = _resultsList.fold(0, (previousValue, element) => previousValue += element.valueAccomplished ?? 0.0);

    _emitSorted();
  }

  void setSortOption(GoalsSortOption option) {
    if (sortOption == option) return;
    sortOption = option;
    _emitSorted();
  }

  void _emitSorted() {
    if (_streamController.isClosed) return;
    final sorted = List<GoalsResponse>.from(_resultsList)..sort(_compare);
    _streamController.sink.add(sorted);
  }

  int _compare(GoalsResponse a, GoalsResponse b) {
    switch (sortOption) {
      case GoalsSortOption.dateDesc:
        return compareDate(b.date, a.date);
      case GoalsSortOption.dateAsc:
        return compareDate(a.date, b.date);
      case GoalsSortOption.percentDesc:
        return compareNum(b.percent, a.percent);
      case GoalsSortOption.percentAsc:
        return compareNum(a.percent, b.percent);
      case GoalsSortOption.valueDesc:
        return compareNum(b.valueAccomplished, a.valueAccomplished);
      case GoalsSortOption.nameAsc:
        return compareText(a.representativeName, b.representativeName);
    }
  }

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
