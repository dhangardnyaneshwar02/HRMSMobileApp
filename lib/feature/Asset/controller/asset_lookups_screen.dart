import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controller/asset_controller.dart';
import '../model/asset_lookup_model.dart'; // Adjust path based on your structure


class AssetLookupsScreen extends StatelessWidget {
  const AssetLookupsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Locate the already registered AssetController
    final AssetController controller = Get.find<AssetController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Asset Lookup Groups'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () => controller.fetchLookups(),
            tooltip: 'Refresh Lookups',
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildSectionHeader('Asset Statuses'),
            Obx(() => _buildLookupGroupList(controller.statuses)),
            const Divider(height: 32),

            _buildSectionHeader('Categories'),
            Obx(() => _buildLookupGroupList(controller.categories)),
            const Divider(height: 32),

            _buildSectionHeader('Departments'),
            Obx(() => _buildLookupGroupList(controller.departments)),
            const Divider(height: 32),

            _buildSectionHeader('Branches'),
            Obx(() => _buildLookupGroupList(controller.branches)),
            const Divider(height: 32),

            _buildSectionHeader('Business Units'),
            Obx(() => _buildLookupGroupList(controller.businessUnits)),
            const Divider(height: 32),

            _buildSectionHeader('Asset Types'),
            Obx(() => _buildLookupGroupList(controller.types)),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: Colors.blueAccent,
        ),
      ),
    );
  }

  Widget _buildLookupGroupList(List<AssetLookupItem> lookupList) {
    if (lookupList.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8.0),
        child: Text(
          'No items found.',
          style: TextStyle(color: Colors.grey, fontStyle: FontStyle.italic),
        ),
      );
    }

    return Card(
      elevation: 1,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      child: ListView.separated(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: lookupList.length,
        separatorBuilder: (context, index) => const Divider(height: 1),
        itemBuilder: (context, index) {
          final item = lookupList[index];
          return ListTile(
            leading: CircleAvatar(
              radius: 16,
              backgroundColor: Colors.blue.shade50,
              child: Text(
                '#${item.id}',
                style: TextStyle(fontSize: 12, color: Colors.blue.shade800, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(
              item.name,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: item.code != null ? Text('Code: ${item.code}') : null,
          );
        },
      ),
    );
  }
}