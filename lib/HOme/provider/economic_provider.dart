import 'package:flutter/foundation.dart';
import '../../services/open_router.dart';
import '../../services/utils/economic_key_normalizer.dart';
import '../model/economic_model.dart';


class EconomicProvider extends ChangeNotifier {
  EconomicSnapshot? snapshot;
  bool loading = false;

  Future<void> loadIndiaEconomicSnapshot() async {
    try {
      loading = true;
      notifyListeners();

      debugPrint("📊 Fetching India economic snapshot");

      final data = await OpenRouterService.fetchIndiaEconomicAssets();

      debugPrint("📦 Raw economic_snapshot:");
      debugPrint(data["economic_snapshot"].toString());

      final normalized = normalizeEconomicSnapshot(
        Map<String, dynamic>.from(data["economic_snapshot"]),
      );

      debugPrint("🧹 Normalized snapshot:");
      debugPrint(normalized.toString());

      snapshot = EconomicSnapshot.fromJson(normalized);

      debugPrint("✅ EconomicSnapshot created successfully");

    } catch (e, stack) {
      debugPrint("❌ EconomicProvider Error: $e");
      debugPrint(stack.toString());
    } finally {
      loading = false;
      notifyListeners();
    }
  }
}