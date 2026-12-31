import 'package:flutter/material.dart';
import 'package:women_cloth_shop/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import '../components/app_image.dart';
import '../components/navigation_bar_widget.dart';
import '../components/glass_bottom_nav_widget.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  DateTime? selectedDate;
  String? selectedSlot;

  final List<String> slots = [
    "10:00 AM",
    "11:30 AM",
    "01:00 PM",
    "02:30 PM",
    "04:00 PM",
    "05:30 PM",
  ];

  Future<void> pickDate() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) setState(() => selectedDate = date);
  }

  void confirmBooking() {
    if (selectedDate == null || selectedSlot == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select date and time")),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AppointmentSummaryPage(date: selectedDate!, slot: selectedSlot!),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 0,
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NavigationBarWidget(
                onMenuTap: () => Navigator.maybePop(context),
              ),
              const SizedBox(height: 20),

              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.large),
                child: Stack(
                  children: [
                    AppImage(
                      "assets/images/promotion5.jpg",
                      decodeWidth: 900,
                      height: 280,
                      width: double.infinity,
                      fit: BoxFit.cover,
                    ),
                    Container(
                      height: 280,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.05),
                            Colors.black.withOpacity(0.35),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              Text(
                "The Art of Bespoke Elegance",
                style: GoogleFonts.cormorantGaramond(
                  fontSize: AppText.display,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                "Step into a world of unhurried precision. Our atelier sessions are designed for the woman who seeks intention in every silhouette.",
                style: GoogleFonts.inter(
                  fontSize: AppText.body,
                  height: 1.7,
                  color: AppColors.textMuted,
                ),
              ),
              const SizedBox(height: 24),

              _buildAtelierCard(),
              const SizedBox(height: 26),
              Text(
                "Curated Exclusivity",
                style: GoogleFonts.inter(
                  fontSize: AppText.title,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                ),
              ),
              const SizedBox(height: 14),
              _buildFeatureRow(
                "Bespoke curation",
                "Personalized wardrobe consultation with premium textile selection.",
              ),
              _buildFeatureRow(
                "Precision metrics",
                "Full body measurements and posture mapping for flawless fit.",
              ),
              _buildFeatureRow(
                "Artisan refreshments",
                "Champagne and curated tea service during styling.",
              ),
              _buildFeatureRow(
                "Aftercare plan",
                "Lifetime garment care guidance and styling follow-up.",
              ),
              const SizedBox(height: 24),

              Row(
                children: [
                  Expanded(
                    child: _buildSelectionCard(
                      title: "Select Date",
                      value: selectedDate == null
                          ? "Choose"
                          : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                      icon: Icons.date_range,
                      onTap: pickDate,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: _buildSelectionCard(
                      title: "Time slot",
                      value: selectedSlot ?? "Pick time",
                      icon: Icons.access_time,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: slots.map((slot) {
                  final isSelected = selectedSlot == slot;
                  return ChoiceChip(
                    label: Text(slot),
                    selected: isSelected,
                    selectedColor: AppColors.accent,
                    backgroundColor: Colors.white,
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AppColors.text,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                      side: BorderSide(
                        color: isSelected
                            ? Colors.transparent
                            : AppColors.border,
                      ),
                    ),
                    onSelected: (_) => setState(() => selectedSlot = slot),
                  );
                }).toList(),
              ),
              const SizedBox(height: 28),
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.large),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 18,
                      offset: const Offset(0, 10),
                    ),
                  ],
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "Appointment Summary",
                      style: GoogleFonts.inter(
                        fontSize: AppText.title,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _buildSummaryRow("Service", "Private Suite Tailoring"),
                    const SizedBox(height: 10),
                    _buildSummaryRow("Duration", "120 Minutes"),
                    const SizedBox(height: 10),
                    _buildSummaryRow("Stylist", "Evelyn Vane"),
                    const SizedBox(height: 10),
                    _buildSummaryRow("Location", "The Atelier Suite, Flagship"),
                    const SizedBox(height: 10),
                    _buildSummaryRow(
                      "Date",
                      selectedDate == null
                          ? "Not selected"
                          : "${selectedDate!.day}/${selectedDate!.month}/${selectedDate!.year}",
                    ),
                    const SizedBox(height: 10),
                    _buildSummaryRow("Time", selectedSlot ?? "Not selected"),
                    const SizedBox(height: 20),
                    const Divider(color: AppColors.border),
                    const SizedBox(height: 18),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          "Total",
                          style: GoogleFonts.inter(
                            fontSize: AppText.title,
                            color: AppColors.textMuted,
                          ),
                        ),
                        Text(
                          "\$250.00",
                          style: GoogleFonts.comfortaa(
                            fontSize: AppText.heading,
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 22),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: confirmBooking,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.accent,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(AppRadius.medium),
                          ),
                        ),
                        child: Text(
                          "CONFIRM APPOINTMENT",
                          style: GoogleFonts.inter(
                            fontSize: AppText.title,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
            ],
          ),
        ),
      ),

      bottomNavigationBar: const GlassBottomNavWidget(),
    );
  }

  Widget _buildAtelierCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.large),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      padding: const EdgeInsets.all(22),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "120 Minutes",
                      style: GoogleFonts.inter(
                        fontSize: AppText.title,
                        fontWeight: FontWeight.w700,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      "The Atelier Suite",
                      style: GoogleFonts.inter(
                        fontSize: AppText.body,
                        color: AppColors.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  color: AppColors.accent,
                  borderRadius: BorderRadius.circular(AppRadius.medium),
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                child: Text(
                  "From \$250",
                  style: GoogleFonts.inter(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: AppText.body,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Wrap(
            spacing: 12,
            runSpacing: 10,
            children: [
              _buildInfoBadge(Icons.event, "Private Suite"),
              _buildInfoBadge(Icons.spa, "Tailoring"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInfoBadge(IconData icon, String label) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: AppColors.accent),
          const SizedBox(width: 8),
          Text(
            label,
            style: GoogleFonts.inter(
              color: AppColors.accent,
              fontSize: AppText.body,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 3),
            width: 8,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.accent,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: AppText.title,
                    fontWeight: FontWeight.w700,
                    color: AppColors.text,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  subtitle,
                  style: GoogleFonts.inter(
                    fontSize: AppText.body,
                    height: 1.55,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSelectionCard({
    required String title,
    required String value,
    required IconData icon,
    VoidCallback? onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.medium),
          border: Border.all(color: AppColors.border),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: AppColors.accent, size: 20),
                const SizedBox(width: 10),
                Expanded(child: Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: AppText.body,
                    color: AppColors.textMuted,
                    fontWeight: FontWeight.w600,
                  ),
                )),
              ],
            ),
            const SizedBox(height: 14),
            Text(
              value,
              style: GoogleFonts.inter(
                fontSize: AppText.title,
                fontWeight: FontWeight.w700,
                color: AppColors.text,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: GoogleFonts.inter(fontSize: AppText.body, color: AppColors.textMuted),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 2,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: GoogleFonts.inter(
              fontSize: AppText.body,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
        ),
      ],
    );
  }
}

//
// Appointment Summary Page
//
class AppointmentSummaryPage extends StatelessWidget {
  final DateTime date;
  final String slot;

  const AppointmentSummaryPage({
    super.key,
    required this.date,
    required this.slot,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 0,
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              NavigationBarWidget(
                onMenuTap: () => Navigator.maybePop(context),
              ),
              const SizedBox(height: 24),
              Text(
                "Appointment Summary",
                style: GoogleFonts.cormorantGaramond(
                  fontSize: AppText.display,
                  fontWeight: FontWeight.w700,
                  color: AppColors.text,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 20),
              _buildInfoRow("Service Type", "Private Suite Tailoring"),
              const SizedBox(height: 10),
              _buildInfoRow("Duration", "120 Minutes"),
              const SizedBox(height: 10),
              _buildInfoRow("Stylist", "Evelyn Vane"),
              const SizedBox(height: 10),
              _buildInfoRow("Location", "The Atelier Suite, Flagship"),
              const SizedBox(height: 20),
              _buildInfoRow(
                "Date",
                date.toLocal().toString().split(' ')[0],
              ),
              const SizedBox(height: 10),
              _buildInfoRow("Time", slot),
              const SizedBox(height: 20),
              const Divider(color: AppColors.border),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "TOTAL FEE",
                    style: GoogleFonts.inter(
                      fontSize: AppText.title,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textMuted,
                    ),
                  ),
                  Text(
                    "\$250.00",
                    style: GoogleFonts.cormorantGaramond(
                      fontSize: AppText.heading,
                      fontWeight: FontWeight.w700,
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(
                          "Booking Confirmed",
                          style: GoogleFonts.inter(
                            fontWeight: FontWeight.w700,
                            color: AppColors.text,
                          ),
                        ),
                        content: Text(
                          "Your appointment has been successfully booked.\n\n"
                          "We look forward to seeing you at The Atelier Suite!",
                          style: GoogleFonts.inter(
                            color: AppColors.textMuted,
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () {
                              Navigator.pop(context);
                              Navigator.pop(context);
                            },
                            child: Text(
                              "OK",
                              style: GoogleFonts.inter(
                                fontWeight: FontWeight.w600,
                                color: AppColors.accent,
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppRadius.medium),
                    ),
                  ),
                  child: Text(
                    "CONFIRM APPOINTMENT",
                    style: GoogleFonts.inter(
                      fontSize: AppText.title,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Text(
                  "FREE CANCELLATION UP TO 24 HOURS BEFORE",
                  style: GoogleFonts.inter(
                    color: AppColors.textMuted,
                    fontSize: AppText.caption,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      bottomNavigationBar: const GlassBottomNavWidget(),
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppRadius.medium),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: AppText.body,
              color: AppColors.textMuted,
            ),
          ),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: AppText.body,
              fontWeight: FontWeight.w600,
              color: AppColors.text,
            ),
          ),
        ],
      ),
    );
  }
}