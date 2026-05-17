import 'package:anywork_frontend/core/providers/auth_provider.dart';
import 'package:anywork_frontend/core/providers/task_provider.dart';
import 'package:anywork_frontend/utilities/colors.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class TaskDetails extends StatefulWidget {
  const TaskDetails({super.key, required this.task});

  final Map<String, dynamic> task;

  @override
  State<TaskDetails> createState() => _TaskDetailsState();
}

class _TaskDetailsState extends State<TaskDetails> {
  bool _hasApplied = false;
  bool _isApplying = false;
  List<Map<String, dynamic>> _applicants = [];
  bool _isLoadingApplicants = false;
  String? _assigningApplicantId;
  String? _assignedToId;
  late String _currentStatus;

  String get _taskId {
    final id = widget.task['_id'] ?? widget.task['id'];
    if (id == null || id.toString().isEmpty) {
      debugPrint("❌ ERROR: Task ID is missing");
    }
    return id.toString();
  }

  bool get _isPoster {
    final auth = context.read<AuthProvider>();
    final posterData = widget.task['poster'];
    String? posterId;

    if (posterData is String) {
      posterId = posterData;
    } else if (posterData is Map) {
      posterId = (posterData['_id'] ?? posterData['id'])?.toString();
    }

    return auth.userId == posterId;
  }

  @override
  void initState() {
    super.initState();
    _hasApplied = widget.task['hasApplied'] == true;
    _currentStatus = widget.task['status'] ?? 'open';
    _assignedToId = widget.task['assignedTo'] is Map
        ? (widget.task['assignedTo']['_id'] ?? widget.task['assignedTo']['id'])
              ?.toString()
        : widget.task['assignedTo']?.toString();

    if (_isPoster && _currentStatus == 'open') {
      _loadApplicants();
    }
  }

  Future<void> _loadApplicants() async {
    setState(() => _isLoadingApplicants = true);
    final apps = await context.read<TaskProvider>().fetchApplicants(_taskId);
    if (mounted) {
      setState(() {
        _applicants = apps;
        _isLoadingApplicants = false;
      });
    }
  }

  Future<void> _handleAssign(String applicantId) async {
    setState(() => _assigningApplicantId = applicantId);

    final success = await context.read<TaskProvider>().assignTask(
      _taskId,
      applicantId,
    );

    if (!mounted) return;

    setState(() {
      _assigningApplicantId = null;
      if (success) {
        _currentStatus = 'assigned';
        _assignedToId = applicantId;
      }
    });

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Task assigned successfully!")),
      );
      Navigator.pop(context);
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Failed to assign task.")));
    }
  }

  @override
  Widget build(BuildContext context) {
    final formatter = NumberFormat("#,##0", "en_US");

    final String category = widget.task['category'] ?? 'N/A';
    final String description = widget.task['description'] ?? 'No description';
    final String location = widget.task['location'] ?? 'N/A';
    final String status = _currentStatus;

    final budget = widget.task['budget'] as Map<String, dynamic>?;
    final double amount = (budget?['amount'] as num?)?.toDouble() ?? 0;
    final String type = budget?['type'] ?? 'fixed';
    final bool isFixed = type == 'fixed';

    final String? deadlineRaw = widget.task['deadline'];
    DateTime? deadline;
    if (deadlineRaw != null) {
      try {
        deadline = DateTime.parse(deadlineRaw);
      } catch (_) {}
    }

    final IconData categoryIcon = _iconForCategory(category);
    final bool isOpen = status == 'open';

    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: CustomScrollView(
        slivers: [
          /// ── SLIVER APP BAR ──
          SliverAppBar(
            expandedHeight: 200,
            pinned: true,
            backgroundColor: Colors.black,
            flexibleSpace: FlexibleSpaceBar(
              background: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black, Color(0xFF2C2C2C)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 40),
                      Container(
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.15),
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.orange.withOpacity(0.4),
                            width: 2,
                          ),
                        ),
                        child: Icon(
                          categoryIcon,
                          color: Colors.orange,
                          size: 36,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        category,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      _StatusBadge(status: status),
                    ],
                  ),
                ),
              ),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
          ),

          /// ── BODY ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _BudgetCard(
                    amount: amount,
                    isFixed: isFixed,
                    formatter: formatter,
                  ),

                  const SizedBox(height: 20),

                  _SectionCard(
                    children: [
                      _DetailTile(
                        icon: Icons.description_outlined,
                        label: "Description",
                        value: description,
                        isMultiLine: true,
                      ),
                      const _Divider(),
                      _DetailTile(
                        icon: Icons.location_on_outlined,
                        label: "Location",
                        value: location,
                      ),
                      const _Divider(),
                      _DetailTile(
                        icon: Icons.calendar_today_outlined,
                        label: "Deadline",
                        value: deadline != null
                            ? "${deadline.day}/${deadline.month}/${deadline.year}"
                                  " • ${TimeOfDay.fromDateTime(deadline).format(context)}"
                            : "Not specified",
                      ),
                      const _Divider(),
                      _DetailTile(
                        icon: Icons.category_outlined,
                        label: "Category",
                        value: category,
                      ),
                    ],
                  ),

                  if (_isPoster && status == 'assigned' && _assignedToId != null) ...[
                    const SizedBox(height: 20),
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue.shade50,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: Colors.blue.shade200),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.check_circle, color: Colors.blue),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  "Task assigned to:",
                                  style: TextStyle(fontSize: 12, color: Colors.blueGrey),
                                ),
                                Text(
                                  _applicants.firstWhere((a) => (a['_id'] ?? a['id']).toString() == _assignedToId, orElse: () => {'name': 'Selected Worker'})['name'],
                                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                          ElevatedButton.icon(
                            onPressed: () {
                              final worker = _applicants.firstWhere(
                                (a) => (a['_id'] ?? a['id']).toString() == _assignedToId,
                                orElse: () => <String, dynamic>{'_id': _assignedToId, 'name': 'Worker'},
                              );
                              context.push('/chat-room', extra: <String, dynamic>{
                                'recipient': worker,
                              });
                            },
                            icon: const Icon(Icons.message_outlined, size: 16, color: Colors.white),
                            label: const Text("Message", style: TextStyle(color: Colors.white, fontSize: 12)),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.blue,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],

                  const SizedBox(height: 30),

                  /// ── APPLICANTS SECTION (FOR POSTER) ──
                  if (_isPoster && (isOpen || status == 'assigned')) ...[
                    const Text(
                      "Applicants",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (_isLoadingApplicants)
                      const Center(child: CircularProgressIndicator())
                    else if (_applicants.isEmpty)
                      const Text(
                        "No applicants yet.",
                        style: TextStyle(color: Colors.grey),
                      )
                    else
                      ..._applicants.map((app) {
                        final appId = (app['_id'] ?? app['id']).toString();
                        return _ApplicantCard(
                          applicant: app,
                          isAssigning: _assigningApplicantId == appId,
                          isAssigned: _assignedToId == appId,
                          onAssign: () => _handleAssign(appId),
                        );
                      }),
                  ],

                  /// Apply button — hidden if task is not open or if user is poster
                  if (isOpen && !_isPoster)
                    SizedBox(
                      width: double.infinity,
                      height: 55,
                      child: ElevatedButton.icon(
                        onPressed: (_hasApplied || _isApplying)
                            ? null
                            : () => _showApplyConfirmation(context),
                        icon: _isApplying
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : Icon(
                                _hasApplied
                                    ? Icons.check_circle
                                    : Icons.check_circle_outline,
                                color: Colors.white,
                              ),
                        label: Text(
                          _isApplying
                              ? "Applying..."
                              : _hasApplied
                              ? "Applied"
                              : "Apply for Task",
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: _hasApplied
                              ? Colors.grey[600]
                              : Colors.black,
                          disabledBackgroundColor: _hasApplied
                              ? Colors.grey[600]
                              : Colors.black54,
                          disabledForegroundColor: Colors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30),
                          ),
                        ),
                      ),
                    ),

                  if (!isOpen) ...[
                    Container(
                      width: double.infinity,
                      height: 55,
                      decoration: BoxDecoration(
                        color: Colors.red[50],
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: Colors.red.shade200),
                      ),
                      child: const Center(
                        child: Text(
                          "This task has been assigned",
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                    if (_assignedToId == context.read<AuthProvider>().userId) ...[
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 55,
                        child: ElevatedButton.icon(
                          onPressed: () {
                            final posterData = widget.task['poster'];
                            final Map<String, dynamic> recipient;
                            if (posterData is Map) {
                              recipient = Map<String, dynamic>.from(posterData);
                            } else {
                              recipient = <String, dynamic>{'_id': posterData.toString(), 'name': 'Employer'};
                            }
                            context.push('/chat-room', extra: <String, dynamic>{
                              'recipient': recipient,
                            });
                          },
                          icon: const Icon(Icons.message_outlined, color: Colors.white),
                          label: const Text(
                            "Message Employer",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 15,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(30),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],

                  const SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showApplyConfirmation(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            const SizedBox(height: 20),
            const Icon(Icons.check_circle, color: Colors.green, size: 50),
            const SizedBox(height: 12),
            const Text(
              "Apply for this task?",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              "The task poster will be notified of your application.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),
            Row(
              children: [
                /// Cancel — just closes the sheet
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text("Cancel"),
                  ),
                ),

                const SizedBox(width: 12),

                /// Confirm — calls provider
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      Navigator.pop(context); // close sheet first

                      // Remember if the user had already applied before
                      // this call (covers the "Already applied" server path).
                      final wasAlreadyApplied = _hasApplied;

                      setState(() => _isApplying = true);

                      final success = await context
                          .read<TaskProvider>()
                          .applyForTask(_taskId);

                      if (!mounted) return;

                      setState(() {
                        _isApplying = false;
                        if (success) _hasApplied = true;
                      });

                      String message;
                      if (success && wasAlreadyApplied) {
                        message = "You've already applied for this task.";
                      } else if (success) {
                        message = "Successfully applied!";
                      } else {
                        message = "Failed to apply. Try again.";
                      }

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(message),
                          backgroundColor: success
                              ? Colors.green
                              : Colors.redAccent,
                          behavior: SnackBarBehavior.floating,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.black,
                      minimumSize: const Size(0, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(30),
                      ),
                    ),
                    child: const Text(
                      "Confirm",
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );
  }

  IconData _iconForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'cleaning':
        return Icons.cleaning_services_outlined;
      case 'delivery':
        return Icons.fire_truck_outlined;
      case 'errands':
        return Icons.shopping_basket_outlined;
      case 'handyman':
        return Icons.build_outlined;
      case 'tutoring':
        return Icons.menu_book_outlined;
      default:
        return Icons.work_outline;
    }
  }
}

class _ApplicantCard extends StatelessWidget {
  const _ApplicantCard({
    required this.applicant,
    required this.onAssign,
    required this.isAssigning,
    required this.isAssigned,
  });

  final Map<String, dynamic> applicant;
  final VoidCallback onAssign;
  final bool isAssigning;
  final bool isAssigned;

  @override
  Widget build(BuildContext context) {
    final String name = applicant['name'] ?? 'Unknown User';
    final String? avatar = applicant['avatar'];
    final String skill = applicant['skill'] ?? 'No skill listed';

    return GestureDetector(
      onTap: () => context.push('/user-profile', extra: applicant),
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            Shadows
                .soft, // use the app's shadow if available or keep the manual one
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundImage: avatar != null ? NetworkImage(avatar) : null,
              child: avatar == null ? Text(name[0].toUpperCase()) : null,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(
                    skill,
                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            ),
            // Message Button
            IconButton(
              icon: const Icon(
                Icons.chat_bubble_outline,
                size: 20,
                color: Colors.black54,
              ),
              onPressed: () => context.push('/chat-room', extra: <String, dynamic>{
                'recipient': applicant,
              }),
            ),
            const SizedBox(width: 4),
            ElevatedButton(
              onPressed: (isAssigning || isAssigned) ? null : onAssign,
              style: ElevatedButton.styleFrom(
                backgroundColor: isAssigned ? Colors.grey[400] : Colors.black,
                disabledBackgroundColor: isAssigned
                    ? Colors.grey[400]
                    : Colors.black54,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                minimumSize: const Size(0, 36),
              ),
              child: isAssigning
                  ? const SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2,
                      ),
                    )
                  : Text(
                      isAssigned ? "Assigned" : "Assign",
                      style: const TextStyle(color: Colors.white, fontSize: 11),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ── Shadows Utility (Mock if not exists)
class Shadows {
  static final soft = BoxShadow(
    color: Colors.black.withOpacity(0.05),
    blurRadius: 5,
    offset: const Offset(0, 2),
  );
}

/// ── PRIVATE WIDGETS ──────────────────────────────────────

class _BudgetCard extends StatelessWidget {
  const _BudgetCard({
    required this.amount,
    required this.isFixed,
    required this.formatter,
  });

  final double amount;
  final bool isFixed;
  final NumberFormat formatter;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFFFF3E0), Color(0xFFFFE0B2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.orange.withOpacity(0.3)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.payments_outlined, color: Colors.orange),
          ),
          const SizedBox(width: 14),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                "BUDGET",
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.orange,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "₦${formatter.format(amount.toInt())}",
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: Colors.black,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              isFixed ? "Fixed" : "Hourly",
              style: const TextStyle(color: Colors.white, fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(children: children),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
    this.isMultiLine = false,
  });

  final IconData icon;
  final String label;
  final String value;
  final bool isMultiLine;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        crossAxisAlignment: isMultiLine
            ? CrossAxisAlignment.start
            : CrossAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.grey[100],
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 18, color: Colors.black54),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Divider extends StatelessWidget {
  const _Divider();

  @override
  Widget build(BuildContext context) {
    return Divider(height: 1, color: Colors.grey[100], indent: 16);
  }
}

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({required this.status});

  final String status;

  @override
  Widget build(BuildContext context) {
    final isOpen = status == 'open' || status == 'available';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
      decoration: BoxDecoration(
        color: isOpen
            ? Colors.green.withOpacity(0.2)
            : Colors.red.withOpacity(0.2),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: isOpen ? Colors.green : Colors.red, width: 1),
      ),
      child: Text(
        isOpen ? "OPEN" : "CLOSED",
        style: TextStyle(
          color: isOpen ? Colors.green : Colors.red,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
