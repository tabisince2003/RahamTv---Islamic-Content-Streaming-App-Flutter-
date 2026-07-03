import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:url_launcher/url_launcher.dart';
import '../theme/app_tokens.dart';
import '../widgets/glass_card.dart';

class ContactUsScreen extends StatefulWidget {
  const ContactUsScreen({super.key});

  @override
  State<ContactUsScreen> createState() => _ContactUsScreenState();
}

class _ContactUsScreenState extends State<ContactUsScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _emailController = TextEditingController();
  final _subjectController = TextEditingController();
  final _messageController = TextEditingController();
  bool _agreeToTerms = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _subjectController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  Future<void> _launchPhone() async {
    final url = Uri.parse('tel:+17187360440');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Future<void> _launchEmail() async {
    final url = Uri.parse('mailto:almuneerfoundation@gmail.com');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    }
  }

  Future<void> _launchMaps() async {
    final url = Uri.parse('https://maps.google.com/?q=195-04+Hillside+ave+Hollis+NY+11423');
    if (await canLaunchUrl(url)) {
      await launchUrl(url, mode: LaunchMode.externalApplication);
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate() && _agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Message sent successfully! We will get back to you soon.')),
      );
      _nameController.clear();
      _phoneController.clear();
      _emailController.clear();
      _subjectController.clear();
      _messageController.clear();
      setState(() => _agreeToTerms = false);
    } else if (!_agreeToTerms) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please agree to terms and policy.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isWide = MediaQuery.of(context).size.width > 700;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Contact Us',
          style: GoogleFonts.montserrat(fontWeight: FontWeight.w700),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(AppTokens.space20, AppTokens.space20, AppTokens.space20, MediaQuery.of(context).padding.bottom + 90),
        child: isWide ? _buildWideLayout(cs) : _buildNarrowLayout(cs),
      ),
    );
  }

  Widget _buildWideLayout(ColorScheme cs) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(flex: 3, child: _buildForm(cs)),
        const SizedBox(width: 32),
        Expanded(flex: 2, child: _buildContactDetails(cs)),
      ],
    );
  }

  Widget _buildNarrowLayout(ColorScheme cs) {
    return Column(
      children: [
        _buildContactDetails(cs),
        SizedBox(height: AppTokens.space24),
        _buildForm(cs),
      ],
    );
  }

  Widget _buildContactDetails(ColorScheme cs) {
    return GlassCard(
      padding: const EdgeInsets.all(AppTokens.space24),
      borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusLg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Get in Touch',
            style: GoogleFonts.montserrat(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: cs.onSurface,
            ),
          ),
          SizedBox(height: AppTokens.space24),
          _ContactDetailItem(
            icon: Icons.location_on_outlined,
            label: 'Address',
            value: '195-04 Hillside ave Hollis NY 11423',
            onTap: _launchMaps,
            cs: cs,
          ),
          SizedBox(height: AppTokens.space20),
          _ContactDetailItem(
            icon: Icons.phone_outlined,
            label: 'Phone',
            value: '7187360440',
            onTap: _launchPhone,
            cs: cs,
          ),
          SizedBox(height: AppTokens.space20),
          _ContactDetailItem(
            icon: Icons.email_outlined,
            label: 'E-mail',
            value: 'almuneerfoundation@gmail.com',
            onTap: _launchEmail,
            cs: cs,
          ),
        ],
      ),
    );
  }

  Widget _buildForm(ColorScheme cs) {
    return Form(
      key: _formKey,
      child: GlassCard(
        padding: const EdgeInsets.all(AppTokens.space24),
        borderRadius: const BorderRadius.all(Radius.circular(AppTokens.radiusLg)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Send us a Message',
              style: GoogleFonts.montserrat(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: cs.onSurface,
              ),
            ),
            SizedBox(height: AppTokens.space24),
            Row(
              children: [
                Expanded(
                  child: _buildField(
                    controller: _nameController,
                    label: 'Full Name',
                    cs: cs,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppTokens.space16),
            Row(
              children: [
                Expanded(
                  child: _buildField(
                    controller: _phoneController,
                    label: 'Mobile Number',
                    cs: cs,
                    keyboardType: TextInputType.phone,
                  ),
                ),
                SizedBox(width: AppTokens.space16),
                Expanded(
                  child: _buildField(
                    controller: _emailController,
                    label: 'Email',
                    cs: cs,
                    keyboardType: TextInputType.emailAddress,
                  ),
                ),
              ],
            ),
            SizedBox(height: AppTokens.space16),
            _buildField(
              controller: _subjectController,
              label: 'Subject',
              cs: cs,
            ),
            SizedBox(height: AppTokens.space16),
            _buildField(
              controller: _messageController,
              label: 'Message',
              cs: cs,
              maxLines: 5,
            ),
            SizedBox(height: AppTokens.space16),
            Row(
              children: [
                Checkbox(
                  value: _agreeToTerms,
                  onChanged: (val) => setState(() => _agreeToTerms = val ?? false),
                  activeColor: cs.primary,
                ),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      text: 'I agree to ',
                      style: GoogleFonts.inter(fontSize: 13, color: cs.onSurfaceVariant),
                      children: [
                        TextSpan(
                          text: 'terms and policy',
                          style: GoogleFonts.inter(
                            fontSize: 13,
                            color: cs.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: AppTokens.space8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton(
                onPressed: _submitForm,
                style: ElevatedButton.styleFrom(
                  backgroundColor: cs.primary,
                  foregroundColor: cs.onPrimary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppTokens.radiusMd),
                  ),
                ),
                child: Text(
                  'Send Message',
                  style: GoogleFonts.inter(
                    fontWeight: FontWeight.w700,
                    fontSize: 15,
                  ),
                ),
              ),
            ),
            SizedBox(height: AppTokens.space8),
            Text(
              '* These fields are required.',
              style: GoogleFonts.inter(
                fontSize: 11,
                color: cs.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required ColorScheme cs,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: GoogleFonts.inter(fontSize: 14),
      decoration: InputDecoration(
        labelText: '$label *',
        labelStyle: GoogleFonts.inter(
          fontSize: 13,
          color: cs.onSurfaceVariant,
        ),
        filled: true,
        fillColor: cs.surface,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: cs.outline.withValues(alpha: 0.3)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: cs.outline.withValues(alpha: 0.3)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: cs.primary, width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
      validator: (val) {
        if (val == null || val.isEmpty) return 'Required';
        return null;
      },
    );
  }
}

class _ContactDetailItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final VoidCallback onTap;
  final ColorScheme cs;

  const _ContactDetailItem({
    required this.icon,
    required this.label,
    required this.value,
    required this.onTap,
    required this.cs,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.all(8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: cs.primary, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: GoogleFonts.montserrat(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: cs.onSurface,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    value,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: cs.primary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
