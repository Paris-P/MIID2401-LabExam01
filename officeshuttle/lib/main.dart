import 'package:flutter/material.dart';

// --- 1. Data Model ---
// คลาสสำหรับเก็บข้อมูลรถตู้
class ShuttleModel {
  final String id;
  final String driverName;
  final String plateNumber;
  final String capacity;
  List<String> stops; // รายการจุดจอด (แก้ไขลำดับได้)

  ShuttleModel({
    required this.id,
    required this.driverName,
    required this.plateNumber,
    required this.capacity,
    required this.stops,
  });
}

void main() {
  runApp(const OfficeShuttleApp());
}

// --- 2. Main Entry & Routes ---
class OfficeShuttleApp extends StatelessWidget {
  const OfficeShuttleApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Office Shuttle',
      theme: ThemeData(primarySwatch: Colors.indigo, useMaterial3: true),
      // กำหนด Route สำหรับ Navigator
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/add': (context) => const AddVehicleScreen(),
        // '/route': จะเรียกใช้ผ่าน MaterialPageRoute เพื่อส่งค่า arguments
      },
    );
  }
}

// --- 3. Screen 1: Home Dashboard (Dismissible) ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // ข้อมูลตัวอย่างเริ่มต้น
  final List<ShuttleModel> _shuttles = [
    ShuttleModel(
      id: '1',
      driverName: 'สมชาย ใจดี',
      plateNumber: '1กข-5678',
      capacity: '12',
      stops: ['ตึกอำนวยการ', 'โรงอาหารกลาง', 'หอพัก A', 'ประตู 1'],
    ),
    ShuttleModel(
      id: '2',
      driverName: 'วิชัย ขับไว',
      plateNumber: 'ฮฮ-9999',
      capacity: '10',
      stops: ['ลานจอดรถ', 'ตึกวิศวะ', 'ตึกแพทย์', 'โรงอาหารกลาง'],
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'รายการเดินรถวันนี้',
          style: TextStyle(color: Color(0xFFFFFFFF)),
        ),
        backgroundColor: Color(0xFF9E34EB),
      ),
      body: _shuttles.isEmpty
          ? const Center(child: Text('ไม่มีรถวิ่งในขณะนี้'))
          : ListView.builder(
              itemCount: _shuttles.length,
              itemBuilder: (context, index) {
                final item = _shuttles[index];

                // [Requirement] Dismissible: ปัดเพื่อลบ
                return Dismissible(
                  key: Key(item.id), // Key ต้องไม่ซ้ำกัน
                  background: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  direction: DismissDirection.endToStart,
                  onDismissed: (direction) {
                    setState(() {
                      _shuttles.removeAt(index);
                    });
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'รถทะเบียน ${item.plateNumber} จบงานแล้ว',
                        ),
                      ),
                    );
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Colors.indigo.shade100,
                        child: const Icon(
                          Icons.directions_bus,
                          color: Colors.indigo,
                        ),
                      ),
                      title: Text(item.driverName),
                      subtitle: Text(
                        'ทะเบียน: ${item.plateNumber} | ที่นั่ง: ${item.capacity}',
                      ),
                      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                      onTap: () {
                        // [Requirement] Navigator: ไปหน้าจัดการเส้นทาง
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) =>
                                RouteManageScreen(shuttle: item),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          // [Requirement] Navigator: รอรับค่าที่ส่งกลับจากหน้า Form
          final result = await Navigator.pushNamed(context, '/add');
          if (result is ShuttleModel) {
            setState(() {
              _shuttles.add(result);
            });
          }
        },
        label: const Text(
          'เพิ่มรถเข้ากะ',
          style: TextStyle(color: Color(0xFFFFFFFF)),
        ),
        icon: const Icon(Icons.add, color: Color(0xFFFFFFFF)),
        backgroundColor: Color(0xFF9E34EB),
        hoverColor: Color(0xFF5F0B9C),
      ),
    );
  }
}

// --- 4. Screen 2: Add Vehicle Form (Validation) ---
class AddVehicleScreen extends StatefulWidget {
  const AddVehicleScreen({super.key});

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final _formKey = GlobalKey<FormState>();

  // Controllers
  final _driverController = TextEditingController();
  final _plateController = TextEditingController();
  final _capacityController = TextEditingController();

  @override
  void dispose() {
    _driverController.dispose();
    _plateController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      // สร้างข้อมูลใหม่
      final newShuttle = ShuttleModel(
        id: DateTime.now().toString(), // สร้าง ID มั่วๆ จากเวลา
        driverName: _driverController.text,
        plateNumber: _plateController.text,
        capacity: _capacityController.text,
        stops: ['จุดเริ่มต้น', 'จุดแวะพัก', 'จุดสิ้นสุด'], // ค่า Default
      );

      // ส่งข้อมูลกลับไปหน้าแรก
      Navigator.pop(context, newShuttle);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('ลงทะเบียนรถใหม่')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              // [Requirement] Validation Field 1
              TextFormField(
                controller: _driverController,
                decoration: const InputDecoration(
                  labelText: 'ชื่อคนขับ',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'กรุณาระบุชื่อคนขับ';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // [Requirement] Validation Field 2
              TextFormField(
                controller: _plateController,
                decoration: const InputDecoration(
                  labelText: 'เลขทะเบียน',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.length < 4) {
                    return 'เลขทะเบียนต้องยาวกว่า 3 ตัวอักษร';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // [Requirement] Validation Field 3
              TextFormField(
                controller: _capacityController,
                decoration: const InputDecoration(
                  labelText: 'จำนวนที่นั่ง',
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'กรุณาระบุจำนวน';
                  }
                  if (int.tryParse(value) == null || int.parse(value) <= 0) {
                    return 'ต้องเป็นตัวเลขที่มากกว่า 0';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                  backgroundColor: Color(0xFF9E34EB),
                ),
                child: const Text(
                  'บันทึกข้อมูล',
                  style: TextStyle(color: Color(0xFFFFFFFF)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- 5. Screen 3: Route Manager (ReorderableListView) ---
class RouteManageScreen extends StatefulWidget {
  final ShuttleModel shuttle;

  const RouteManageScreen({super.key, required this.shuttle});

  @override
  State<RouteManageScreen> createState() => _RouteManageScreenState();
}

class _RouteManageScreenState extends State<RouteManageScreen> {
  late List<String> _stops;

  @override
  void initState() {
    super.initState();
    // Copy list เพื่อไม่ให้กระทบตัวแปรต้นฉบับทันที (หรือถ้าอยากให้กระทบเลยก็ใช้ตัวเดิมได้)
    _stops = List.from(widget.shuttle.stops);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('จัดลำดับจุดจอด: ${widget.shuttle.driverName}'),
      ),
      body: Column(
        children: [
          const Padding(
            padding: EdgeInsets.all(16.0),
            child: Text(
              'กดค้างแล้วลากเพื่อสลับลำดับจุดจอด',
              style: TextStyle(fontStyle: FontStyle.italic, color: Colors.grey),
            ),
          ),
          Expanded(
            // [Requirement] ReorderableListView
            child: ReorderableListView(
              onReorder: (int oldIndex, int newIndex) {
                setState(() {
                  // Logic การสลับตำแหน่งมาตรฐานของ Flutter
                  if (oldIndex < newIndex) {
                    newIndex -= 1;
                  }
                  final String item = _stops.removeAt(oldIndex);
                  _stops.insert(newIndex, item);

                  // อัปเดตข้อมูลกลับไปยัง Model หลัก (ใน Memory)
                  widget.shuttle.stops = _stops;
                });
              },
              children: [
                for (int i = 0; i < _stops.length; i++)
                  ListTile(
                    // Key สำคัญมากสำหรับ ReorderableListView
                    key: ValueKey(_stops[i]),
                    leading: CircleAvatar(
                      backgroundColor: Colors.orange.shade100,
                      child: Text('${i + 1}'),
                    ),
                    title: Text(_stops[i]),
                    trailing: const Icon(Icons.drag_handle),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
