import 'package:flutter/material.dart';
import '../services/api_service.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key});

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _guestsController = TextEditingController(text: "2");
  final _requestController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  bool _isLoading = false;

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime(2025),
    );
    if (date != null) {
      if (!mounted) return; // Check mounted
      final time = await showTimePicker(context: context, initialTime: _selectedTime);
      if (time != null) {
        setState(() {
          _selectedDate = date;
          _selectedTime = time;
        });
      }
    }
  }

  void _submit() async {
    setState(() => _isLoading = true);
    
    final dt = DateTime(
      _selectedDate.year, _selectedDate.month, _selectedDate.day,
      _selectedTime.hour, _selectedTime.minute
    );
    
    final success = await ApiService.createReservation(
      dt.toIso8601String(),
      int.tryParse(_guestsController.text) ?? 2,
      _requestController.text,
    );

    setState(() => _isLoading = false);

    // --- SỬA LỖI: Check mounted trước khi dùng context ---
    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Đặt bàn thành công!")));
      Navigator.pop(context, true);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Lỗi đặt bàn"), backgroundColor: Colors.red));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Đặt Bàn Mới"), backgroundColor: Colors.orange),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            ListTile(
              title: Text("Thời gian: ${_selectedDate.day}/${_selectedDate.month} - ${_selectedTime.format(context)}"),
              trailing: const Icon(Icons.calendar_today, color: Colors.orange),
              onTap: _pickDateTime,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10), side: const BorderSide(color: Colors.grey)),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _guestsController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: "Số lượng khách", border: OutlineInputBorder(), prefixIcon: Icon(Icons.people)),
            ),
            const SizedBox(height: 15),
            TextField(
              controller: _requestController,
              decoration: const InputDecoration(labelText: "Yêu cầu đặc biệt", border: OutlineInputBorder(), prefixIcon: Icon(Icons.note)),
              maxLines: 2,
            ),
            const SizedBox(height: 30),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _isLoading ? null : _submit,
                style: ElevatedButton.styleFrom(backgroundColor: Colors.orange[800]),
                child: _isLoading ? const CircularProgressIndicator(color: Colors.white) : const Text("XÁC NHẬN ĐẶT BÀN", style: TextStyle(color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }
}