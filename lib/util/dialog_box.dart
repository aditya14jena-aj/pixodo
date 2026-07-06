import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:google_fonts/google_fonts.dart';
import '../providers/todo_provider.dart';
import '../data/todo_model.dart';

class DialogBox extends StatefulWidget {
  final Todo? todo;
  // UPDATED: onSave now accepts isCompleted
  final Future<void> Function(String title, {int? dueDate, int category, bool isCompleted}) onSave;
  final VoidCallback onCancel;

  const DialogBox({super.key, this.todo, required this.onSave, required this.onCancel});

  @override
  State<DialogBox> createState() => _DialogBoxState();
}

class _DialogBoxState extends State<DialogBox> with SingleTickerProviderStateMixin {
  late TextEditingController _controller;
  DateTime? _selectedDate;
  int _selectedCategory = 0;
  bool _isCompleted = false; // Local state for completion toggle
  final _focusNode = FocusNode();
  
  late AnimationController _animController;
  late Animation<double> _heightAnim;
  bool _showDetails = false;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.todo?.title ?? '');
    _selectedDate = widget.todo?.dueDate != null ? DateTime.fromMillisecondsSinceEpoch(widget.todo!.dueDate!) : null;
    _selectedCategory = widget.todo?.categoryIndex ?? 0;
    _isCompleted = widget.todo?.isCompleted ?? false; // INIT FROM MODEL
    
    _animController = AnimationController(vsync: this, duration: const Duration(milliseconds: 250));
    _heightAnim = CurvedAnimation(parent: _animController, curve: Curves.easeInOut);
    
    WidgetsBinding.instance.addPostFrameCallback((_) => _focusNode.requestFocus());
  }

  @override
  void dispose() {
    _controller.dispose(); _focusNode.dispose(); _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.todo != null;

    return AlertDialog(
      backgroundColor: Colors.yellow[300],
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      title: Text(isEditing ? 'Edit Task' : 'New Task', style: GoogleFonts.pixelifySans(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black87)),
      content: SingleChildScrollView(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          // TITLE INPUT
          TextField(
            controller: _controller, focusNode: _focusNode,
            textInputAction: _showDetails ? TextInputAction.next : TextInputAction.done,
            onSubmitted: (_) => _showDetails ? _focusNode.requestFocus() : _validateAndSave(),
            style: GoogleFonts.pixelifySans(fontSize: 18, color: Colors.black),
            decoration: InputDecoration(
              hintText: 'What needs to be done?', hintStyle: GoogleFonts.pixelifySans(color: Colors.grey[600]),
              filled: true, fillColor: Colors.yellow[100],
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10), borderSide: BorderSide.none),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            ),
          ),
          
          // EXPANDABLE DETAILS
          SizeTransition(
            sizeFactor: _heightAnim,
            axisAlignment: -1.0,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 16),
                Container(height: 1, color: Colors.black12),
                const SizedBox(height: 12),
                
                // DUE DATE ROW
                _DetailRow(
                  icon: Icons.calendar_today_rounded,
                  label: 'Due Date',
                  value: _selectedDate == null ? 'Add Date' : DateFormat('MMM d, h:mm a').format(_selectedDate!),
                  valueColor: _selectedDate == null ? Colors.teal : Colors.black87,
                  onTap: _pickDateTime,
                  trailing: _selectedDate != null ? IconButton(icon: Icon(Icons.clear_rounded, size: 18, color: Colors.grey[600]), onPressed: () => setState(() => _selectedDate = null), splashRadius: 20) : null,
                ),
                const SizedBox(height: 12),
                
                // TAG ROW
                _DetailRow(
                  icon: Icons.label_rounded,
                  label: 'Tag',
                  value: TodoProvider.categoryNames[_selectedCategory],
                  valueColor: _selectedCategory == 0 ? Colors.teal : TodoProvider.categoryColors[_selectedCategory],
                  onTap: _showTagPicker,
                ),
                
                // COMPLETION TOGGLE (ONLY WHEN EDITING)
                if (isEditing) ...[
                  const SizedBox(height: 12),
                  _DetailRow(
                    icon: _isCompleted ? Icons.check_circle_rounded : Icons.radio_button_unchecked_rounded,
                    label: 'Status',
                    value: _isCompleted ? 'Completed' : 'Active',
                    valueColor: _isCompleted ? Colors.teal : Colors.grey[700]!,
                    onTap: () => setState(() => _isCompleted = !_isCompleted),
                  ),
                ],
              ],
            ),
          ),
        ]),
      ),
      actionsAlignment: MainAxisAlignment.spaceBetween,
      actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      actions: [
        TextButton.icon(
          icon: AnimatedRotation(turns: _showDetails ? 0.5 : 0, duration: const Duration(milliseconds: 200), child: Icon(Icons.tune_rounded, size: 20, color: Colors.grey[700])),
          label: Text(_showDetails ? 'HIDE DETAILS' : 'SHOW DETAILS', style: GoogleFonts.pixelifySans(fontSize: 13, color: Colors.grey[700], fontWeight: FontWeight.bold)),
          onPressed: () => setState(() {
            _showDetails = !_showDetails;
            _showDetails ? _animController.forward() : _animController.reverse();
          }),
        ),
        Row(mainAxisSize: MainAxisSize.min, children: [
          TextButton(onPressed: widget.onCancel, child: Text('CANCEL', style: GoogleFonts.pixelifySans(color: Colors.grey[700]))),
          const SizedBox(width: 8),
          ElevatedButton(
            onPressed: _validateAndSave,
            style: ElevatedButton.styleFrom(backgroundColor: Colors.teal, foregroundColor: Colors.white, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)), padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12)),
            child: Text(isEditing ? 'UPDATE' : 'SAVE', style: GoogleFonts.pixelifySans(fontWeight: FontWeight.bold)),
          ),
        ]),
      ],
    );
  }

  // Helper Row Widget
  Widget _DetailRow({required IconData icon, required String label, required String value, required Color valueColor, required VoidCallback onTap, Widget? trailing}) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
        child: Row(children: [
          Icon(icon, size: 20, color: Colors.grey[700]),
          const SizedBox(width: 12),
          Text('$label:', style: GoogleFonts.pixelifySans(fontSize: 16, color: Colors.black87)),
          const SizedBox(width: 12),
          Expanded(child: Text(value, style: GoogleFonts.pixelifySans(fontSize: 14, color: valueColor, fontWeight: FontWeight.w500), overflow: TextOverflow.ellipsis)),
          if (trailing != null) trailing,
        ]),
      ),
    );
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(context: context, initialDate: _selectedDate ?? DateTime.now(), firstDate: DateTime.now(), lastDate: DateTime.now().add(const Duration(days: 365)), builder: (ctx, child) => Theme(data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: Colors.teal)), child: child!));
    if (date == null) return;
    final time = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_selectedDate ?? DateTime.now()), builder: (ctx, child) => Theme(data: Theme.of(ctx).copyWith(colorScheme: const ColorScheme.light(primary: Colors.teal)), child: child!));
    if (time == null) return;
    setState(() => _selectedDate = DateTime(date.year, date.month, date.day, time.hour, time.minute));
  }

  void _showTagPicker() {
    showModalBottomSheet(context: context, backgroundColor: Colors.yellow[200], shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))), builder: (_) => SafeArea(child: Column(mainAxisSize: MainAxisSize.min, children: [
      Container(width: 40, height: 4, margin: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: Colors.black26, borderRadius: BorderRadius.circular(2))),
      ...List.generate(4, (i) => ListTile(
        title: Row(children: [
          if (i > 0) Container(width: 12, height: 12, decoration: BoxDecoration(color: TodoProvider.categoryColors[i], shape: BoxShape.circle), margin: const EdgeInsets.only(right: 12)),
          Text(TodoProvider.categoryNames[i], style: GoogleFonts.pixelifySans(fontSize: 18, color: _selectedCategory == i ? Colors.teal : Colors.black87)),
        ]),
        trailing: _selectedCategory == i ? const Icon(Icons.check, color: Colors.teal) : null,
        onTap: () { setState(() => _selectedCategory = i); Navigator.pop(context); },
      )),
    ])));
  }

  void _validateAndSave() async {
    final text = _controller.text.trim();
    if (text.isEmpty) { HapticFeedback.heavyImpact(); return; }
    HapticFeedback.lightImpact();
    // PASS isCompleted HERE
    await widget.onSave(text, dueDate: _selectedDate?.millisecondsSinceEpoch, category: _selectedCategory, isCompleted: _isCompleted);
    if (mounted) widget.onCancel();
  }
}
