# 购物车技师选择功能使用说明

## 功能概述

开单页面的购物车现在提供了明显的技师选择功能，用户可以为每个服务项目选择负责的技师。

## 功能特点

### 1. **明显的视觉提示**
- 每个购物车项目下方都显示技师选择下拉框
- 添加了粉色的"技师"标签，方便识别
- 下拉框有边框包裹，更容易找到和点击

### 2. **改进的布局**
- 下拉框宽度增加，使用 `Expanded` 组件充分利用可用空间
- 添加了 8 像素的上边距（之前是 4 像素），使布局更清晰
- 每个项目之间有更明显的分隔

### 3. **清晰的选项**
- 默认显示"未选择"选项，提示用户需要选择技师
- 所有可用技师都在下拉列表中显示
- 选中的技师会显示在输入框中

### 4. **缺失数据处理**
- 如果系统中没有技师数据，显示橙色的警告提示"暂无技师"
- 使用警告图标吸引用户注意

## 使用步骤

1. **添加服务到购物车**
   - 在"项目"标签页选择服务项目，点击"+"按钮添加到购物车
   - 或在"套餐"标签页添加套餐
   - 或在"已购套餐"标签页使用客户的已有套餐

2. **选择技师**
   - 打开购物车面板
   - 在购物车中找到对应的服务项目
   - 点击"技师"下拉框
   - 从列表中选择技师

3. **确认订单**
   - 确保所有项目都选择了技师（系统会检查）
   - 点击"确认收款"按钮
   - 完成支付

## 技术实现

### 数据结构
```dart
class CartItem {
  int? technicianId;      // 技师ID
  String? technicianName; // 技师姓名
  // ... 其他字段
}
```

### 数据加载
```dart
Future<void> _loadData() async {
  final results = await Future.wait([
    _repository.getProjects(),
    _repository.getPackages(),
    _repository.getEmployees(), // 包含技师列表
  ]);

  // 过滤出角色为 technician 的员工
  final technicians = (results[2] as List)
      .where((e) => e['role_code'] == 'technician')
      .toList();

  setState(() {
    _technicians = technicians;
  });
}
```

### 更新技师
```dart
void _updateTechnician(int index, int? technicianId, String? technicianName) {
  setState(() {
    _cart[index].technicianId = technicianId;
    _cart[index].technicianName = technicianName;
  });
}
```

### 订单验证
```dart
void _submitOrder() {
  // 检查是否所有项目都选择了技师
  final noTechItem = _cart.firstWhere(
    (c) => c.technicianId == null,
    orElse: () => CartItem(itemType: 0, name: '', unitPrice: 0),
  );

  if (noTechItem.technicianId == null && noTechItem.name.isNotEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('请为"${noTechItem.name}"选择技师')),
    );
    return;
  }

  _showSettleDialog();
}
```

## UI 改进

### 修改前
- 下拉框宽度：100 像素
- 上下边距：4 像素
- 无明显标签

### 修改后
- 下拉框宽度：自适应扩展（使用 Expanded 组件）
- 上下边距：8 像素
- 添加粉色"技师"标签
- 添加边框包裹，更易识别
- 显示警告提示（当没有技师时）

## 测试建议

1. **正常流程测试**
   - 添加项目到购物车
   - 选择技师
   - 提交订单
   - 验证数据正确传递

2. **边界情况测试**
   - 没有技师数据时
   - 不选择技师就提交订单
   - 选择后再取消选择
   - 切换不同项目选择不同技师

3. **响应式测试**
   - 桌面模式下购物车面板显示
   - 移动模式下购物车全屏显示
   - 验证两种模式下都能正常选择技师
