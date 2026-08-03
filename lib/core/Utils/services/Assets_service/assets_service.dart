import 'dart:convert';
import '../../../../feature/Asset/model/Asset_handover_model.dart';
import '../../../../feature/Asset/model/asset_lookup_model.dart';
import '../../../../feature/Asset/model/asset_model.dart';
import '../../Urls/urls.dart';
import '../authenticated_http.dart';
import '../token_storage.dart';

class AssetsService {
  static int? _extractAssetId(String raw) {
    final trimmed = raw.trim();

    // Case 1: the whole string is already just a number.
    final direct = int.tryParse(trimmed);
    if (direct != null) return direct;

    final uri = Uri.tryParse(trimmed);
    if (uri == null) return null;
    if (uri.fragment.isNotEmpty) {
      final fragParts =
      uri.fragment.split('/').where((s) => s.isNotEmpty).toList();
      if (fragParts.isNotEmpty) {
        final fromFragment = int.tryParse(fragParts.last);
        if (fromFragment != null) return fromFragment;
      }
    }

    // Case 3: plain path segment, e.g. "/ViewByQR/6" -> 6.
    if (uri.pathSegments.isNotEmpty) {
      final lastSegment = uri.pathSegments.lastWhere(
            (s) => s.isNotEmpty,
        orElse: () => '',
      );
      final fromPath = int.tryParse(lastSegment);
      if (fromPath != null) return fromPath;
    }

    return null;
  }

  static Future<List<AssetModel>> getAssets() async {
    try {
      final token = await TokenStorage.getToken();

      if (token == null) {
        throw Exception('Token is missing');
      }

      final response = await AuthenticatedHttp.get(
        Uri.parse(BaseUrls.assetsList),
        headers: {
          'accept': '*/*',
          'Authorization': 'Bearer $token',
        },
      );

      print("ASSET URL => ${BaseUrls.assetsList}");
      print("ASSET STATUS => ${response.statusCode}");
      print("ASSET RESPONSE => ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);

        final List<dynamic> assetsJson = json['assets'] ?? [];

        return assetsJson.map((e) => AssetModel.fromJson(e)).toList();
      } else if (response.statusCode == 401) {
        return [];
      } else {
        throw Exception(
            'Failed to load assets. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      print("ASSET ERROR => $e");
      rethrow;
    }
  }

  static Future<AssetModel?> getAssetByCode(String code) async {
    try {
      final token = await TokenStorage.getToken();

      if (token == null) {
        throw Exception('Token is missing');
      }

      // The API expects the numeric asset id in the path. The QR code
      // may contain either a bare id ("23") or a full URL whose last
      // path segment is the id (e.g. "https://host/Asset/ViewByQR/6").
      final id = _extractAssetId(code);
      if (id == null) {
        throw Exception(
            'Scanned value "$code" does not contain a valid asset id.');
      }

      final response = await AuthenticatedHttp.get(
        Uri.parse(BaseUrls.assetScan(id)),
        headers: {
          'accept': '*/*',
          'Authorization': 'Bearer $token',
        },
      );

      print("ASSET SCAN URL => ${BaseUrls.assetScan(id)}");
      print("ASSET SCAN STATUS => ${response.statusCode}");
      print("ASSET SCAN RESPONSE => ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);
        return AssetModel.fromJson(json);
      } else if (response.statusCode == 404) {
        return null;
      } else {
        throw Exception(
            'Failed to load asset. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      print("ASSET SCAN ERROR => $e");
      rethrow;
    }
  }

  /// GET $base/api/assethandover/list
  ///
  /// Confirmed response shape: { "items": [ {...handover fields...} ] }
  /// — a genuine handover transaction list (handOverBy/handOverTo/
  /// handOverDate/etc.), not asset-shaped data. Parses into
  /// AssetHandoverModel accordingly.
  static Future<List<AssetHandoverModel>> assethandover() async {
    try {
      final token = await TokenStorage.getToken();

      if (token == null) {
        throw Exception('Token is missing');
      }

      final response = await AuthenticatedHttp.get(
        Uri.parse(BaseUrls.assetHandOverList),
        headers: {
          'accept': '*/*',
          'Authorization': 'Bearer $token',
        },
      );

      print("ASSET HANDOVER URL => ${BaseUrls.assetHandOverList}");
      print("ASSET HANDOVER STATUS => ${response.statusCode}");
      print("ASSET HANDOVER RESPONSE => ${response.body}");

      if (response.statusCode == 200) {
        final Map<String, dynamic> json = jsonDecode(response.body);

        final List<dynamic> itemsJson = json['items'] ?? [];

        return itemsJson
            .map((e) => AssetHandoverModel.fromJson(e))
            .toList();
      } else if (response.statusCode == 401) {
        return [];
      } else {
        throw Exception(
            'Failed to load asset handovers. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      print("ASSET HANDOVER ERROR => $e");
      rethrow;
    }
  }

  /// POST $base/api/assethandover
  ///
  /// Confirmed request body:
  /// {
  ///   "assetId": 25,
  ///   "handoverDate": "2026-07-14T14:30:00Z",
  ///   "handoverToEmployeeId": 541,
  ///   "location": "Pune Office",
  ///   "remarks": "Testing handover"
  /// }
  /// Response: { "success": true, "message": "Asset handed over successfully." }
  static Future<void> submitAssetHandover(Map<String, dynamic> payload) async {
    try {
      final token = await TokenStorage.getToken();

      if (token == null) {
        throw Exception('Token is missing');
      }

      final response = await AuthenticatedHttp.post(
        Uri.parse(BaseUrls.assetHandOver),
        headers: {
          'accept': '*/*',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(payload),
      );

      print("ASSET HANDOVER SUBMIT URL => ${BaseUrls.assetHandOver}");
      print("ASSET HANDOVER SUBMIT STATUS => ${response.statusCode}");
      print("ASSET HANDOVER SUBMIT RESPONSE => ${response.body}");

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(
            'Failed to submit handover. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      print("ASSET HANDOVER SUBMIT ERROR => $e");
      rethrow;
    }
  }

  /// PUT $base/api/assethandover/{id}
  ///
  /// Confirmed request body (no assetId — the record is identified by the
  /// path {id}):
  /// {
  ///   "handoverDate": "2026-07-14T09:58:28.965Z",
  ///   "handoverToEmployeeId": 441,
  ///   "location": "pune",
  ///   "remarks": "working"
  /// }
  /// Response: { "success": true, "message": "Asset handover updated successfully." }
  static Future<void> updateAssetHandover(int id, Map<String, dynamic> payload) async {
    try {
      final token = await TokenStorage.getToken();

      if (token == null) {
        throw Exception('Token is missing');
      }

      final response = await AuthenticatedHttp.put(
        Uri.parse(BaseUrls.assetHandOverEdit(id)),
        headers: {
          'accept': '*/*',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(payload),
      );

      print("ASSET HANDOVER UPDATE URL => ${BaseUrls.assetHandOverEdit(id)}");
      print("ASSET HANDOVER UPDATE STATUS => ${response.statusCode}");
      print("ASSET HANDOVER UPDATE RESPONSE => ${response.body}");

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw Exception(
            'Failed to update handover. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      print("ASSET HANDOVER UPDATE ERROR => $e");
      rethrow;
    }
  }

  /// POST $base/api/asset/Add-Asset
  static Future<AssetModel?> createAsset(Map<String, dynamic> payload) async {
    try {
      final token = await TokenStorage.getToken();
      if (token == null) throw Exception('Token is missing');

      final response = await AuthenticatedHttp.post(
        Uri.parse(BaseUrls.assetsAad),
        headers: {
          'accept': '*/*',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(payload),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        if (response.body.isEmpty) return null;
        return AssetModel.fromJson(jsonDecode(response.body));
      } else {
        throw Exception('Failed to create asset. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

  /// PUT $base/api/asset/{id}
  static Future<bool> updateAsset(int id, Map<String, dynamic> payload) async {
    try {
      final token = await TokenStorage.getToken();
      if (token == null) throw Exception('Token is missing');

      final response = await AuthenticatedHttp.put(
        Uri.parse(BaseUrls.assetEdit(id)),
        headers: {
          'accept': '*/*',
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
        body: jsonEncode(payload),
      );

      print("ASSET EDIT URL => ${BaseUrls.assetEdit(id)}");
      print("ASSET EDIT STATUS => ${response.statusCode}");
      print("ASSET EDIT RESPONSE => ${response.body}");

      if (response.statusCode == 200 || response.statusCode == 204) {
        return true;
      } else {
        throw Exception(
            'Failed to update asset. Status Code: ${response.statusCode}');
      }
    } catch (e) {
      print("ASSET EDIT ERROR => $e");
      rethrow;
    }
  }

  /// GET $base/api/asset/lookups
  static Future<Map<String, List<AssetLookupItem>>> getAssetLookups() async {
    try {
      final token = await TokenStorage.getToken();
      if (token == null) throw Exception('Token is missing');

      final response = await AuthenticatedHttp.get(
        Uri.parse(BaseUrls.assetLookups),
        headers: {
          'accept': '*/*',
          'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        final Map<String, dynamic> fullJson = jsonDecode(response.body);
        // Access the 'data' object returned by your API
        final Map<String, dynamic> data = fullJson['data'] ?? {};

        List<AssetLookupItem> parseList(dynamic list) {
          if (list == null) return [];
          return (list as List).map((e) => AssetLookupItem.fromJson(e)).toList();
        }

        // Map to the specific keys found in your API response
        return {
          'statuses': parseList(data['assetStatuses']),
          'categories': parseList(data['assetCategories']),
          'departments': parseList(data['departments']),
          'branches': parseList(data['branches']),
          'businessUnits': parseList(data['businessUnits']),
          'types': parseList(data['assetTypes']),
        };
      } else {
        throw Exception('Failed to load lookups: ${response.statusCode}');
      }
    } catch (e) {
      rethrow;
    }
  }

}