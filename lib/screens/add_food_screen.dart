import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../models/food_item.dart';
import '../models/food_category.dart';
import '../providers/food_provider.dart';
import '../theme/app_theme.dart';

class AddFoodScreen extends StatefulWidget {
  final FoodItem? editItem;

  const AddFoodScreen({super.key, this.editItem});

  @override
  State<AddFoodScreen> createState() => _AddFoodScreenState();
}

class _AddFoodScreenState extends State<AddFoodScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameCtrl;
  late TextEditingController _quantityCtrl;
  late TextEditingController _unitCtrl;
  late TextEditingController _notesCtrl;
  int? _selectedCategoryId;
  DateTime? _expiryDate;
  bool _hasExpiry = false;

  bool get isEditing => widget.editItem != null;

  @override
  void initState() {
    super.initState();
    _nameCtrl = TextEditingController(text: widget.editItem?.name ?? '');
    _quantityCtrl = TextEditingController(
      text: widget.editItem?.quantity.toString() ?? '1',
    );
    _unitCtrl = TextEditingController(text: widget.editItem?.unit ?? '个');
    _notesCtrl = TextEditingController(text: widget.editItem?.notes ?? '');
    _selectedCategoryId = widget.editItem?.categoryId;
    _expiryDate = widget.editItem?.expiryDate;
    _hasExpiry = widget.editItem?.expiryDate != null;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _quantityCtrl.dispose();
    _unitCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<FoodProvider>();
    final categories = provider.categories;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? '编辑食材' : '添加食材'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            TextFormField(
              controller: _nameCtrl,
              decoration: const InputDecoration(
                labelText: '食材名称',
                hintText: '例如：西红柿',
                prefixIcon: Icon(Icons.restaurant_outlined),
              ),
              validator: (v) => v == null || v.trim().isEmpty ? '请输入名称' : null,
            ),
            const SizedBox(height: 16),
            _buildCategorySelector(categories),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  flex: 2,
                  child: TextFormField(
                    controller: _quantityCtrl,
                    decoration: const InputDecoration(
                      labelText: '数量',
                      prefixIcon: Icon(Icons.numbers),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return '必填';
                      if (double.tryParse(v) == null) return '请输入数字';
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _unitCtrl,
                    decoration: const InputDecoration(
                      labelText: '单位',
                      hintText: '个/斤/袋',
                    ),
                    validator: (v) =>
                        v == null || v.trim().isEmpty ? '必填' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            _buildExpirySection(),
            const SizedBox(height: 16),
            TextFormField(
              controller: _notesCtrl,
              decoration: const InputDecoration(
                labelText: '备注（可选）',
                hintText: '可以记录购买地点、价格等',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
              maxLines: 2,
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => _save(provider),
                child: Text(isEditing ? '保存修改' : '添加食材'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCategorySelector(List<FoodCategory> categories) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: categories.map((cat) {
        final selected = _selectedCategoryId == cat.id;
        return GestureDetector(
          onTap: () => setState(() => _selectedCategoryId = cat.id),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: selected
                  ? Color(cat.color).withOpacity(0.2)
                  : Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(
                color: selected ? Color(cat.color) : const Color(0xFFE0E0E0),
                width: selected ? 2 : 1,
              ),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(cat.emoji, style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 6),
                Text(
                  cat.name,
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                    color: selected ? Color(cat.color) : AppTheme.textPrimary,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildExpirySection() {
    return Column(
      children: [
        SwitchListTile(
          title: const Text('设置保质期'),
          subtitle: _expiryDate != null
              ? Text('过期日期：${DateFormat('yyyy/MM/dd').format(_expiryDate!)}')
              : null,
          value: _hasExpiry,
          activeColor: AppTheme.primary,
          contentPadding: EdgeInsets.zero,
          onChanged: (v) {
            setState(() {
              _hasExpiry = v;
              if (!v) _expiryDate = null;
            });
          },
        ),
        if (_hasExpiry)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.calendar_today, color: AppTheme.primary),
            title: Text(
              _expiryDate != null
                  ? DateFormat('yyyy年MM月dd日').format(_expiryDate!)
                  : '选择过期日期',
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: _pickDate,
          ),
      ],
    );
  }

  Future<void> _pickDate() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? DateTime.now().add(const Duration(days: 7)),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
      locale: const Locale('zh', 'CN'),
    );
    if (date != null) {
      setState(() => _expiryDate = date);
    }
  }

  void _save(FoodProvider provider) {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCategoryId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请选择食材分类')),
      );
      return;
    }

    final item = FoodItem(
      id: widget.editItem?.id,
      name: _nameCtrl.text.trim(),
      categoryId: _selectedCategoryId!,
      quantity: double.parse(_quantityCtrl.text.trim()),
      unit: _unitCtrl.text.trim(),
      expiryDate: _hasExpiry ? _expiryDate : null,
      notes: _notesCtrl.text.trim(),
      purchaseDate: widget.editItem?.purchaseDate ?? DateTime.now(),
    );

    if (isEditing) {
      provider.updateItem(item);
    } else {
      provider.addItem(item);
    }

    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(isEditing ? '已更新' : '已添加 ${item.name}')),
    );
  }
}
