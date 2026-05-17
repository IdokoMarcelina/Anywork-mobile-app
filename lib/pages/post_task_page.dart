import 'package:anywork_frontend/core/providers/task_provider.dart';
import 'package:anywork_frontend/utilities/colors.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class PostTaskPage extends StatefulWidget {
  const PostTaskPage({super.key});

  @override
  State<PostTaskPage> createState() => _PostTaskPageState();
}

class _PostTaskPageState extends State<PostTaskPage> {
  int selectedIndex = -1;
  double budget = 3000;
  bool isFixed = true;
  bool _isPosting = false;

  final formatter = NumberFormat("#,##0", "en_US");
  final descriptionController = TextEditingController();

  String? selectedLocation;
  DateTime? selectedDate;
  TimeOfDay? selectedTime;

  final List<String> lagosLocations = [
    "Yaba",
    "Somolu",
    "Bariga",
    "Shomolu",
    "Surulere",
    "Mushin",
    "Ojuelegba",
    "Maryland",
    "Anthony",
    "Gbagada",
    "Ketu",
    "Mile 12",
    "Magodo",
    "Ojota",
    "Ilupeju",
    "Palmgrove",
    "Fadeyi",
    "Ikotun",
    "Egbeda",
    "Ipaja",
    "Iyana Ipaja",
    "Ayobo",
    "Alimosho",
    "Festac",
    "Amuwo Odofin",
    "Satellite Town",
    "Mile 2",
    "Apapa",
    "Ajegunle",
    "Trade Fair",
    "Ojo",
    "Iba",
    "Okokomaiko",
    "Badagry",
    "Ikorodu",
    "Ebute",
    "Igbogbo",
    "Imota",
    "Victoria Island",
    "Ikoyi",
    "Lekki Phase 1",
    "Lekki Phase 2",
    "Ajah",
    "Sangotedo",
    "Chevron",
    "Jakande",
    "Osapa London",
    "Ikate",
    "VGC",
    "Epe",
    "Ikeja",
    "Alausa",
    "Opebi",
    "Allen",
    "Ogba",
    "Agege",
    "Ifako-Ijaiye",
    "Eti-Osa",
    "Kosofe",
    "Lagos Island",
    "Lagos Mainland",
  ];

  final categories = [
    {"text": "Cleaning", "icon": Icons.cleaning_services_outlined},
    {"text": "Delivery", "icon": Icons.fire_truck_outlined},
    {"text": "Errands", "icon": Icons.shopping_basket_outlined},
    {"text": "Handyman", "icon": Icons.build_outlined},
    {"text": "Tutoring", "icon": Icons.menu_book_outlined},
  ];

  @override
  void dispose() {
    descriptionController.dispose();
    super.dispose();
  }

  Future<void> _submitTask() async {
    // Validation
    if (selectedIndex == -1) {
      _showSnack("Please select a category", isError: true);
      return;
    }
    if (descriptionController.text.trim().isEmpty) {
      _showSnack("Please describe the task", isError: true);
      return;
    }
    if (selectedLocation == null) {
      _showSnack("Please select a location", isError: true);
      return;
    }

    setState(() => _isPosting = true);

    final success = await context.read<TaskProvider>().postTask(
      category: categories[selectedIndex]["text"] as String,
      description: descriptionController.text.trim(),
      amount: budget,
      type: isFixed ? "fixed" : "hourly",
      location: selectedLocation!,
      deadline: selectedDate?.toIso8601String(),
    );

    setState(() => _isPosting = false);

    if (!mounted) return;

    if (success) {
      _showSnack("Task posted successfully!");
      Navigator.pop(context);
    } else {
      _showSnack("Failed to post task. Try again.", isError: true);
    }
  }

  void _showSnack(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.background,
        title: const Text(
          "Post a Task",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// CATEGORY
                    const Text(
                      "Select category",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    SizedBox(height: width * 0.02),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: List.generate(categories.length, (index) {
                          final category = categories[index];
                          return Padding(
                            padding: EdgeInsets.only(right: width * 0.03),
                            child: GestureDetector(
                              onTap: () =>
                                  setState(() => selectedIndex = index),
                              child: CategoryCard(
                                width: width,
                                isActive: selectedIndex == index,
                                categoryText: category["text"] as String,
                                categoryIcon: category["icon"] as IconData,
                              ),
                            ),
                          );
                        }),
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// DESCRIPTION
                    const Text(
                      "Describe the task",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descriptionController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: "What do you need help with? Be specific...",
                        filled: true,
                        fillColor: Colors.grey[200],
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(
                            color: AppColors.primary,
                            width: 1.5,
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// BUDGET
                    const Text(
                      "Budget",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[100],
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "ESTIMATED PRICE",
                            style: TextStyle(fontSize: 12, color: Colors.grey),
                          ),
                          const SizedBox(height: 5),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text(
                                "₦${formatter.format(budget.toInt())}",
                                style: const TextStyle(
                                  fontSize: 22,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Row(
                                children: [
                                  _toggleButton("Fixed", isFixed, () {
                                    setState(() => isFixed = true);
                                  }),
                                  _toggleButton("Hourly", !isFixed, () {
                                    setState(() => isFixed = false);
                                  }),
                                ],
                              ),
                            ],
                          ),
                          Slider(
                            value: budget,
                            min: 2000,
                            max: 50000,
                            activeColor: Colors.orange,
                            onChanged: (value) =>
                                setState(() => budget = value),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// LOCATION
                    const Text(
                      "Location",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: _openLocationPicker,
                      child: Container(
                        height: 60,
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          color: selectedLocation != null
                              ? Colors.green[50]
                              : Colors.green[100],
                          border: Border.all(
                            color: selectedLocation != null
                                ? Colors.green
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.location_on,
                                  size: 20,
                                  color: selectedLocation != null
                                      ? Colors.green
                                      : Colors.black54,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  selectedLocation ?? "Select your area",
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: selectedLocation != null
                                        ? Colors.green[800]
                                        : Colors.black54,
                                  ),
                                ),
                              ],
                            ),
                            Icon(Icons.chevron_right, color: Colors.black38),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    /// DEADLINE
                    const Text(
                      "Deadline",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 10),
                    GestureDetector(
                      onTap: _pickDeadline,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: selectedDate != null
                                ? AppColors.primary.withOpacity(0.4)
                                : Colors.transparent,
                          ),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.calendar_today,
                                  size: 18,
                                  color: selectedDate != null
                                      ? AppColors.primary
                                      : Colors.black54,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  _formatDeadline(),
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: selectedDate != null
                                        ? Colors.black87
                                        : Colors.black45,
                                  ),
                                ),
                              ],
                            ),
                            const Icon(
                              Icons.chevron_right,
                              color: Colors.black38,
                            ),
                          ],
                        ),
                      ),
                    ),

                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),

            /// POST BUTTON
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.black,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              onPressed: _isPosting ? null : _submitTask,
              child: _isPosting
                  ? const SizedBox(
                      height: 22,
                      width: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Text(
                      "Post Your Task ➜",
                      style: TextStyle(color: Colors.white, fontSize: 16),
                    ),
            ),

            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }

  void _openLocationPicker() {
    TextEditingController controller = TextEditingController(
      text: selectedLocation ?? "",
    );
    List<String> filteredLocations = List.from(lagosLocations);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Container(
              height: MediaQuery.of(context).size.height * 0.6,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    "Select Location",
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  const SizedBox(height: 15),
                  TextField(
                    controller: controller,
                    onChanged: (value) {
                      setModalState(() {
                        filteredLocations = lagosLocations
                            .where(
                              (loc) => loc.toLowerCase().contains(
                                value.toLowerCase(),
                              ),
                            )
                            .toList();
                      });
                    },
                    decoration: InputDecoration(
                      hintText: "Type your area (e.g. Yaba, Lekki)",
                      filled: true,
                      fillColor: Colors.grey[200],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                        borderSide: BorderSide.none,
                      ),
                      prefixIcon: const Icon(Icons.search),
                    ),
                  ),
                  const SizedBox(height: 15),
                  Expanded(
                    child: filteredLocations.isEmpty
                        ? const Center(child: Text("No results found"))
                        : ListView.builder(
                            itemCount: filteredLocations.length,
                            itemBuilder: (context, index) {
                              final location = filteredLocations[index];
                              return ListTile(
                                leading: const Icon(
                                  Icons.location_on_outlined,
                                  size: 18,
                                  color: Colors.grey,
                                ),
                                title: Text(location),
                                onTap: () {
                                  setState(() => selectedLocation = location);
                                  Navigator.pop(context);
                                },
                              );
                            },
                          ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Future<void> _pickDeadline() async {
    DateTime now = DateTime.now();
    final DateTime? pickedDate = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? now,
      firstDate: now,
      lastDate: DateTime(now.year + 2),
    );
    if (pickedDate == null) return;

    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: selectedTime ?? TimeOfDay.now(),
    );
    if (pickedTime == null) return;

    setState(() {
      selectedDate = pickedDate;
      selectedTime = pickedTime;
    });
  }

  String _formatDeadline() {
    if (selectedDate == null || selectedTime == null)
      return "Select date & time";
    final date = selectedDate!;
    final time = selectedTime!;
    return "${date.day}/${date.month}/${date.year} • ${time.format(context)}";
  }

  Widget _toggleButton(String text, bool active, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(left: 8),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: active ? Colors.black : Colors.grey[300],
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          text,
          style: TextStyle(color: active ? Colors.white : Colors.black),
        ),
      ),
    );
  }
}

/// CATEGORY CARD
class CategoryCard extends StatelessWidget {
  const CategoryCard({
    super.key,
    required this.width,
    required this.isActive,
    required this.categoryText,
    required this.categoryIcon,
  });

  final double width;
  final bool isActive;
  final String categoryText;
  final IconData categoryIcon;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: width * 0.25,
      width: width * 0.25,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isActive ? Colors.orange : Colors.white,
          width: 3,
        ),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isActive
                  ? Colors.orange.withOpacity(0.2)
                  : Colors.grey[300],
              shape: BoxShape.circle,
            ),
            child: Icon(
              categoryIcon,
              color: isActive ? Colors.orange : Colors.black,
            ),
          ),
          const SizedBox(height: 5),
          Text(
            categoryText,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: isActive ? Colors.orange : Colors.black,
            ),
          ),
        ],
      ),
    );
  }
}
