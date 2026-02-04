import 'package:flutter/material.dart';
import '../services/speed_service.dart';
import '../services/background_service.dart';
import '../utils/speed_formatter.dart';
import '../models/speed_model.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late SpeedService _speedService;
  SpeedData? _currentSpeed;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _speedService = SpeedService();
    
    // الخدمة الخلفية تعمل بالفعل من main.dart
    print('🟢 الشاشة الرئيسية جاهزة والخدمة الخلفية تعمل');
  }

  void _measureSpeed() async {
    setState(() => _isLoading = true);
    
    _currentSpeed = await _speedService.measureSpeed();
    
    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('قياس سرعة الإنترنت'),
        centerTitle: true,
        elevation: 0,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // حالة الخدمة الخلفية
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.green, width: 2),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.check_circle, color: Colors.green),
                      SizedBox(width: 10),
                      Text(
                        'الخدمة الخلفية مُفعّلة',
                        style: TextStyle(
                          color: Colors.green,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),
                
                // عرض القراءات
                if (_currentSpeed != null) ...[
                  _buildSpeedCard('التنزيل', _currentSpeed!.download, '⬇️'),
                  const SizedBox(height: 20),
                  _buildSpeedCard('الرفع', _currentSpeed!.upload, '⬆️'),
                  const SizedBox(height: 10),
                  Text(
                    'آخر تحديث: ${_currentSpeed!.timestamp.toString().split('.').first}',
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ] else
                  const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      '📊 لم يتم قياس السرعة بعد\n\n'
                      'ستتلقى إشعارات تلقائية كل 15 دقيقة\n'
                      'أو اضغط الزر أدناه للقياس الفوري',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                  ),
                const SizedBox(height: 40),
                
                // زر القياس الفوري
                ElevatedButton(
                  onPressed: _isLoading ? null : _measureSpeed,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 15,
                    ),
                    backgroundColor: Colors.blue,
                  ),
                  child: Text(
                    _isLoading ? 'جاري القياس...' : 'قياس سرعتي الآن',
                    style: const TextStyle(fontSize: 16, color: Colors.white),
                  ),
                ),
                
                const SizedBox(height: 30),
                
                // معلومات إضافية
                Container(
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    color: Colors.blue.shade50,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ℹ️ معلومات مهمة:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      SizedBox(height: 8),
                      Text(
                        '• القياس التلقائي كل 15 دقيقة\n'
                        '• يتطلب اتصال إنترنت نشط\n'
                        '• الإشعارات تظهر مباشرة عند القياس\n'
                        '• تأكد من تفعيل الإشعارات',
                        style: TextStyle(fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSpeedCard(String label, double speed, String icon) {
    return Card(
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Text(
              '$icon $label',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 15),
            Text(
              SpeedFormatter.format(speed),
              style: const TextStyle(
                fontSize: 32,
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
