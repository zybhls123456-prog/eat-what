import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/food_item.dart';
import '../models/food_category.dart';

class AiService {
  static const String _keyBaseUrl = 'ai_base_url';
  static const String _keyApiKey = 'ai_api_key';
  static const String _keyModel = 'ai_model';

  static Future<String> getBaseUrl() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyBaseUrl) ?? 'https://api.deepseek.com';
  }

  static Future<String> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyApiKey) ?? '';
  }

  static Future<String> getModel() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_keyModel) ?? 'deepseek-chat';
  }

  static Future<void> saveConfig({
    required String baseUrl,
    required String apiKey,
    required String model,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyBaseUrl, baseUrl);
    await prefs.setString(_keyApiKey, apiKey);
    await prefs.setString(_keyModel, model);
  }

  static Future<bool> isConfigured() async {
    final key = await getApiKey();
    return key.isNotEmpty;
  }

  static Future<String> getRecipeRecommendation({
    required List<FoodItem> items,
    required List<FoodCategory> categories,
  }) async {
    final baseUrl = await getBaseUrl();
    final apiKey = await getApiKey();
    final model = await getModel();

    if (apiKey.isEmpty) {
      return '请先在设置中配置 API 密钥';
    }

    final categoryMap = {for (var c in categories) c.id!: c};

    final nearExpiry = items
        .where((i) => i.expiryStatus.index >= ExpiryStatus.soon.index)
        .toList();
    final normal = items
        .where((i) => i.expiryStatus == ExpiryStatus.normal)
        .toList();

    nearExpiry.sort((a, b) => a.daysUntilExpiry.compareTo(b.daysUntilExpiry));

    final inventory = [
      ...nearExpiry,
      ...normal,
    ];

    final inventoryText = inventory.map((item) {
      final cat = categoryMap[item.categoryId];
      final catName = cat?.name ?? '未知';
      final expiryInfo = item.expiryDate != null
          ? '（${item.daysUntilExpiry >= 0 ? "还有${item.daysUntilExpiry}天过期" : "已过期${-item.daysUntilExpiry}天"}）'
          : '';
      final urgent = item.expiryStatus == ExpiryStatus.expired
          ? '【已过期】'
          : item.expiryStatus == ExpiryStatus.critical
              ? '【请尽快食用】'
              : item.expiryStatus == ExpiryStatus.soon
                  ? '【临近保质期】'
                  : '';
      return '- $urgent${item.name} ${item.quantity}${item.unit}（$catName）$expiryInfo';
    }).join('\n');

    final prompt = '''
你是一个家庭厨师助手，请根据以下冰箱里的食材，推荐 3 道家常菜。

要求：
1. 优先使用临期和已过期的食材
2. 每道菜给出菜名、所需食材清单、简要做法步骤
3. 风格简单家常，适合中国家庭
4. 如果食材太少不足以做成完整菜品，请给出组合建议

当前库存：
$inventoryText

请用中文回答，格式如下：
## 推荐菜 1：菜名
**所需食材：** xxx
**做法：** xxx
''';

    try {
      final response = await http.post(
        Uri.parse('$baseUrl/v1/chat/completions'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $apiKey',
        },
        body: jsonEncode({
          'model': model,
          'messages': [
            {
              'role': 'system',
              'content': '你是一个热心家庭厨师助手，擅长根据现有食材推荐家常菜谱。',
            },
            {'role': 'user', 'content': prompt},
          ],
          'temperature': 0.7,
          'max_tokens': 2000,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'] as String;
      } else {
        return '请求失败：${response.statusCode}\n${response.body}';
      }
    } catch (e) {
      return '网络错误：$e';
    }
  }
}
