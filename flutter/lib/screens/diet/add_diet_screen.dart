import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import '../../providers/mode_provider.dart';
import '../../providers/diet_provider.dart';
import '../../models/diet_log.dart';

/// 添加饮食记录页面
class AddDietScreen extends StatefulWidget {
  const AddDietScreen({super.key});

  @override
  State<AddDietScreen> createState() => _AddDietScreenState();
}

class _AddDietScreenState extends State<AddDietScreen> {
  final _notesController = TextEditingController();
  String _mealType = 'breakfast';
  final List<String> _selectedFoods = [];
  final List<String> _imagePaths = [];

  final Map<String, List<String>> _commonFoods = {
    '主食': ['米饭', '面条', '馒头', '粥', '面包'],
    '蔬菜': ['青菜', '胡萝卜', '土豆', '番茄', '黄瓜'],
    '肉类': ['鸡肉', '鱼肉', '猪肉', '牛肉', '鸡蛋'],
    '汤类': ['鸡汤', '鱼汤', '蔬菜汤', '排骨汤'],
    '水果': ['苹果', '香蕉', '橙子', '葡萄', '西瓜'],
  };

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isElderMode = context.watch<ModeProvider>().isElderMode;

    return Scaffold(
      appBar: AppBar(
        title: const Text('记录饮食'),
      ),
      body: ListView(
        padding: EdgeInsets.all(isElderMode ? 24 : 16),
        children: [
          // 餐次选择
          _buildSectionTitle('餐次', isElderMode),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'breakfast', label: Text('早餐')),
              ButtonSegment(value: 'lunch', label: Text('午餐')),
              ButtonSegment(value: 'dinner', label: Text('晚餐')),
              ButtonSegment(value: 'snack', label: Text('加餐')),
            ],
            selected: {_mealType},
            onSelectionChanged: (Set<String> selection) {
              setState(() => _mealType = selection.first);
            },
          ),
          SizedBox(height: isElderMode ? 24 : 16),

          // 拍照记录
          _buildSectionTitle('拍照记录（可选）', isElderMode),
          GestureDetector(
            onTap: _pickImage,
            child: Container(
              height: isElderMode ? 160 : 120,
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: _imagePaths.isNotEmpty
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(16),
                      child: Image.network(
                        _imagePaths.first,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => _buildPlaceholder(isElderMode),
                      ),
                    )
                  : _buildPlaceholder(isElderMode),
            ),
          ),
          SizedBox(height: isElderMode ? 24 : 16),

          // 常见食物选择
          _buildSectionTitle('选择食物', isElderMode),
          ..._commonFoods.entries.map((entry) {
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: EdgeInsets.symmetric(vertical: isElderMode ? 8 : 4),
                  child: Text(
                    entry.key,
                    style: TextStyle(
                      fontSize: isElderMode ? 16 : 14,
                      color: Colors.grey[600],
                    ),
                  ),
                ),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: entry.value.map((food) {
                    final isSelected = _selectedFoods.contains(food);
                    return FilterChip(
                      label: Text(food),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          if (selected) {
                            _selectedFoods.add(food);
                          } else {
                            _selectedFoods.remove(food);
                          }
                        });
                      },
                      selectedColor: Theme.of(context).colorScheme.primaryContainer,
                    );
                  }).toList(),
                ),
                SizedBox(height: isElderMode ? 12 : 8),
              ],
            );
          }).toList(),

          // 备注
          _buildSectionTitle('备注（可选）', isElderMode),
          TextFormField(
            controller: _notesController,
            maxLines: 2,
            decoration: InputDecoration(
              hintText: '添加备注...',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            style: TextStyle(fontSize: isElderMode ? 18 : 16),
          ),
          SizedBox(height: isElderMode ? 32 : 24),

          // 保存按钮
          ElevatedButton(
            onPressed: _save,
            style: ElevatedButton.styleFrom(
              minimumSize: Size(double.infinity, isElderMode ? 56 : 48),
            ),
            child: Text('保存记录', style: TextStyle(fontSize: isElderMode ? 18 : 16)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, bool isElderMode) {
    return Padding(
      padding: EdgeInsets.only(bottom: isElderMode ? 12 : 8),
      child: Text(
        title,
        style: TextStyle(
          fontSize: isElderMode ? 18 : 16,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildPlaceholder(bool isElderMode) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.camera_alt, size: isElderMode ? 48 : 40, color: Colors.grey[400]),
        SizedBox(height: 8),
        Text(
          '点击拍照记录',
          style: TextStyle(color: Colors.grey[500], fontSize: isElderMode ? 16 : 14),
        ),
      ],
    );
  }

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final image = await picker.pickImage(source: ImageSource.camera);
    if (image != null) {
      setState(() => _imagePaths.add(image.path));
    }
  }

  void _save() {
    if (_selectedFoods.isEmpty && _notesController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请选择食物或添加备注')),
      );
      return;
    }

    final dietLog = DietLog(
      id: DateTime.now().millisecondsSinceEpoch,
      userId: 0,
      mealType: _mealType,
      mealTime: DateTime.now(),
      foodImages: _imagePaths.isNotEmpty ? _imagePaths : null,
      recognizedFoods: _selectedFoods.isNotEmpty ? _selectedFoods : null,
      notes: _notesController.text.isNotEmpty ? _notesController.text : null,
      createdAt: DateTime.now(),
    );

    context.read<DietProvider>().addDietLog(dietLog);
    Navigator.pop(context, true);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('饮食记录已保存')),
    );
  }
}
