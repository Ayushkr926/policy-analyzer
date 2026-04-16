import 'package:flutter/material.dart';
import '../model/home_model.dart';

class HomeProvider extends ChangeNotifier {
  final List<PolicyAnalysis> analyses = [
    PolicyAnalysis(
      title: "Electricity Subsidy Expansion",
      risk: "High",
      debtToGdp: 92.4,
      duration: 5,
    ),
    PolicyAnalysis(
      title: "Income Tax Relief Policy",
      risk: "Medium",
      debtToGdp: 74.1,
      duration: 3,
    ),
  ];
}