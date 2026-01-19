import 'package:flutter/material.dart';

// --- Global Theme Controller ---
final ValueNotifier<ThemeMode> themeNotifier = ValueNotifier(ThemeMode.light);

// --- 1. Data Model ---
class ShuttleModel {
  final String id;
  String driverName;
  String plateNumber;
  String capacity;
  List<String> stops;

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
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeNotifier,
      builder: (context, currentMode, child) {
        return MaterialApp(
          title: 'Office Shuttle Pro',
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          // ปรับ Theme หลักให้เป็นสีม่วงตามที่ขอมา
          theme: ThemeData(
            primaryColor: const Color(0xFF9e34eb),
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF9e34eb), 
              brightness: Brightness.light
            ),
            useMaterial3: true,
            // ตั้งค่า AppBar Theme กลาง (ถ้าไม่กำหนดแยก)
            appBarTheme: const AppBarTheme(
              backgroundColor: Color(0xFF9e34eb),
              titleTextStyle: TextStyle(color: Colors.white, fontSize: 20),
              iconTheme: IconThemeData(color: Colors.white),
            ),
          ),
          darkTheme: ThemeData(
            brightness: Brightness.dark,
            colorScheme: ColorScheme.fromSeed(
              seedColor: const Color(0xFF9e34eb), 
              brightness: Brightness.dark
            ),
            useMaterial3: true,
          ),
          initialRoute: '/onboarding',
          routes: {
            '/onboarding': (context) => const OnboardingScreen(),
            '/home': (context) => const HomeScreen(),
            '/add': (context) => const AddVehicleScreen(),
          },
        );
      },
    );
  }
}

// --- Custom Widget: Animated Button ---
class BouncingButton extends StatefulWidget {
  final Widget child;
  final VoidCallback onPressed;

  const BouncingButton({super.key, required this.child, required this.onPressed});

  @override
  State<BouncingButton> createState() => _BouncingButtonState();
}

class _BouncingButtonState extends State<BouncingButton> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 0.95).animate(_controller);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _controller.forward(),
      onTapUp: (_) {
        _controller.reverse();
        widget.onPressed();
      },
      onTapCancel: () => _controller.reverse(),
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: widget.child,
      ),
    );
  }
}

// --- Screen: Onboarding ---
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  final List<Map<String, String>> _pages = [
    {'title': 'จัดการเที่ยวง่ายๆ', 'desc': 'ตรวจสอบรายการรถและคนขับได้ในหน้าเดียว', 'icon': 'bus'},
    {'title': 'ปรับเส้นทางทันใจ', 'desc': 'ลากและวางเพื่อสลับจุดจอดตามสถานการณ์จริง', 'icon': 'map'},
    {'title': 'ระบบ Dark Mode', 'desc': 'ถนอมสายตาสำหรับการทำงานกะกลางคืน', 'icon': 'moon'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (idx) => setState(() => _currentPage = idx),
                itemBuilder: (context, index) {
                  return Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        index == 2 ? Icons.nights_stay : (index == 1 ? Icons.map : Icons.directions_bus),
                        size: 100,
                        color: const Color(0xFF9e34eb), // สีม่วง
                      ),
                      const SizedBox(height: 30),
                      Text(_pages[index]['title']!, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 15),
                      Text(_pages[index]['desc']!, style: const TextStyle(fontSize: 16), textAlign: TextAlign.center),
                    ],
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                _pages.length,
                (index) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: _currentPage == index ? 20 : 10,
                  height: 10,
                  decoration: BoxDecoration(
                    color: _currentPage == index ? const Color(0xFF9e34eb) : Colors.grey,
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(24.0),
              child: BouncingButton(
                onPressed: () {
                  if (_currentPage == _pages.length - 1) {
                    Navigator.pushReplacementNamed(context, '/home');
                  } else {
                    _pageController.nextPage(duration: const Duration(milliseconds: 300), curve: Curves.easeIn);
                  }
                },
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                  decoration: BoxDecoration(
                    color: const Color(0xFF9e34eb), // สีปุ่มม่วง
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    _currentPage == _pages.length - 1 ? "เริ่มต้นใช้งาน" : "ถัดไป",
                    style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Screen: Home Dashboard ---
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  List<ShuttleModel> _shuttles = [
    ShuttleModel(id: '1', driverName: 'สมชาย ใจดี', plateNumber: '1กข-5678', capacity: '12', stops: ['ตึกอำนวยการ', 'โรงอาหาร', 'หอพัก']),
    ShuttleModel(id: '2', driverName: 'วิชัย ขับไว', plateNumber: 'ฮฮ-9999', capacity: '10', stops: ['ลานจอดรถ', 'ตึกวิศวะ', 'ตึกแพทย์']),
  ];

  String _searchQuery = "";

  @override
  Widget build(BuildContext context) {
    final filteredList = _shuttles.where((s) {
      return s.driverName.contains(_searchQuery) || s.plateNumber.contains(_searchQuery);
    }).toList();

    return Scaffold(
      // [Update Color] AppBar สีม่วง
      appBar: AppBar(
        title: const Text(
          'รายการเดินรถวันนี้',
          style: TextStyle(color: Color(0xFFFFFFFF)),
        ),
        backgroundColor: const Color(0xFF9e34eb),
        iconTheme: const IconThemeData(color: Colors.white), // ให้ไอคอนเป็นสีขาว
        actions: [
          IconButton(
            icon: Icon(themeNotifier.value == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () {
              themeNotifier.value = themeNotifier.value == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
            },
          )
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'ค้นหาชื่อ หรือ ทะเบียน...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                filled: true,
              ),
              onChanged: (val) {
                setState(() => _searchQuery = val);
              },
            ),
          ),
          Expanded(
            child: ListView.builder(
              itemCount: filteredList.length,
              itemBuilder: (context, index) {
                final item = filteredList[index];
                return Dismissible(
                  key: Key(item.id),
                  background: Container(
                    color: Colors.green,
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 20),
                    child: const Row(children: [Icon(Icons.edit, color: Colors.white), SizedBox(width: 8), Text("แก้ไข", style: TextStyle(color: Colors.white))]),
                  ),
                  secondaryBackground: Container(
                    color: Colors.red,
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    child: const Row(mainAxisAlignment: MainAxisAlignment.end, children: [Text("ลบ", style: TextStyle(color: Colors.white)), SizedBox(width: 8), Icon(Icons.delete, color: Colors.white)]),
                  ),
                  confirmDismiss: (direction) async {
                    if (direction == DismissDirection.startToEnd) {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (c) => AddVehicleScreen(shuttleToEdit: item)),
                      );
                      if (result != null && result is ShuttleModel) {
                        setState(() {
                          item.driverName = result.driverName;
                          item.plateNumber = result.plateNumber;
                          item.capacity = result.capacity;
                        });
                      }
                      return false;
                    } else {
                      return true;
                    }
                  },
                  onDismissed: (direction) {
                    if (direction == DismissDirection.endToStart) {
                      setState(() => _shuttles.remove(item));
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('ลบ ${item.driverName} แล้ว')));
                    }
                  },
                  child: Card(
                    margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: const Color(0xFF9e34eb).withOpacity(0.2), // สีม่วงจาง
                        child: Text(item.capacity, style: const TextStyle(color: Color(0xFF9e34eb))),
                      ),
                      title: Text(item.driverName),
                      subtitle: Text(item.plateNumber),
                      trailing: const Icon(Icons.drag_handle),
                      onTap: () {
                        Navigator.push(context, MaterialPageRoute(builder: (c) => RouteManageScreen(shuttle: item)));
                      },
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
      // [Update Color] Floating Action Button สีม่วง
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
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
        backgroundColor: const Color(0xFF9e34eb),
        hoverColor: const Color(0xFF5f0b9c),
      ),
    );
  }
}

// --- Screen: Add/Edit Vehicle ---
class AddVehicleScreen extends StatefulWidget {
  final ShuttleModel? shuttleToEdit;

  const AddVehicleScreen({super.key, this.shuttleToEdit});

  @override
  State<AddVehicleScreen> createState() => _AddVehicleScreenState();
}

class _AddVehicleScreenState extends State<AddVehicleScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _driverController;
  late TextEditingController _plateController;
  late TextEditingController _capacityController;

  @override
  void initState() {
    super.initState();
    _driverController = TextEditingController(text: widget.shuttleToEdit?.driverName ?? "");
    _plateController = TextEditingController(text: widget.shuttleToEdit?.plateNumber ?? "");
    _capacityController = TextEditingController(text: widget.shuttleToEdit?.capacity ?? "");
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final newShuttle = ShuttleModel(
        id: widget.shuttleToEdit?.id ?? DateTime.now().toString(),
        driverName: _driverController.text,
        plateNumber: _plateController.text,
        capacity: _capacityController.text,
        stops: widget.shuttleToEdit?.stops ?? ['จุดเริ่ม', 'ระหว่างทาง', 'ปลายทาง'],
      );
      Navigator.pop(context, newShuttle);
    }
  }

  @override
  Widget build(BuildContext context) {
    bool isEdit = widget.shuttleToEdit != null;
    return Scaffold(
      // [Update Color] AppBar สีม่วง
      appBar: AppBar(
        title: Text(
          isEdit ? 'แก้ไขข้อมูลรถ' : 'ลงทะเบียนรถใหม่',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF9e34eb),
        iconTheme: const IconThemeData(color: Colors.white), // ลูกศร Back สีขาว
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _driverController,
                decoration: const InputDecoration(labelText: 'ชื่อคนขับ', border: OutlineInputBorder()),
                validator: (v) => v!.isEmpty ? 'ระบุชื่อ' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _plateController,
                decoration: const InputDecoration(labelText: 'ทะเบียน', border: OutlineInputBorder()),
                validator: (v) => v!.length < 4 ? 'อย่างน้อย 4 ตัว' : null,
              ),
              const SizedBox(height: 15),
              TextFormField(
                controller: _capacityController,
                decoration: const InputDecoration(labelText: 'ที่นั่ง', border: OutlineInputBorder()),
                keyboardType: TextInputType.number,
                validator: (v) => int.tryParse(v!) == null ? 'ตัวเลขเท่านั้น' : null,
              ),
              const Spacer(),
              // [Update Color] ElevatedButton สีม่วง
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submitForm,
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                    backgroundColor: const Color(0xFF9E34EB),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text(
                    'บันทึกข้อมูล',
                    style: TextStyle(color: Color(0xFFFFFFFF), fontSize: 18),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// --- Screen: Route Manage ---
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
    _stops = List.from(widget.shuttle.stops);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // [Update Color] AppBar สีม่วง
      appBar: AppBar(
        title: Text(
          'จัดเส้นทาง: ${widget.shuttle.driverName}',
          style: const TextStyle(color: Colors.white),
        ),
        backgroundColor: const Color(0xFF9e34eb),
        iconTheme: const IconThemeData(color: Colors.white), // ลูกศร Back สีขาว
      ),
      body: ReorderableListView(
        onReorder: (oldIndex, newIndex) {
          setState(() {
            if (oldIndex < newIndex) newIndex -= 1;
            final item = _stops.removeAt(oldIndex);
            _stops.insert(newIndex, item);
            widget.shuttle.stops = _stops;
          });
        },
        children: [
          for (final stop in _stops)
            ListTile(
              key: ValueKey(stop),
              leading: const Icon(Icons.location_on, color: Color(0xFF9e34eb)), // ไอคอนสีม่วง
              title: Text(stop),
              trailing: const Icon(Icons.drag_indicator),
            )
        ],
      ),
    );
  }
}