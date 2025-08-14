import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class SupportLinesScreen extends StatelessWidget {
  const SupportLinesScreen({super.key});

  void _handlePhoneNumberPress(String phoneNumber) async {
    final Uri url = Uri.parse('tel:$phoneNumber');
    if (await canLaunchUrl(url)) {
      await launchUrl(url);
    } else {
      debugPrint('No se pudo llamar a $phoneNumber');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Líneas de Ayuda')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Líneas de Ayuda por Provincia',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 15),
            const Text(
              '📞 Nacional',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            _buildPhoneLine(
              'Línea Nacional de Salud Mental: 0800-999-0091 (24 hs)',
              '0800-999-0091',
            ),
            const SizedBox(height: 15),
            const Text(
              '🏙️ Provincias',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
            ),
            _buildPhoneLine(
              'Ciudad de Buenos Aires: 0800-333-1665',
              '0800-333-1665',
            ),
            _buildPhoneLine(
              'Provincia de Buenos Aires: 0800-222-5462',
              '0800-222-5462',
            ),
            _buildPhoneLine('Córdoba: 0800-888-5555', '0800-888-5555'),
            _buildPhoneLine('Santa Fe: 0800-555-6549', '0800-555-6549'),
            _buildPhoneLine('Mendoza: 0800-800-26843', '0800-800-26843'),
            _buildPhoneLine('Tucumán: 0800-4444-999', '0800-4444-999'),
            _buildPhoneLine('Salta: (0387) 4318400', '(0387) 4318400'),
            _buildPhoneLine('Jujuy: 0800-888-4767', '0800-888-4767'),
            _buildPhoneLine('Entre Ríos: 0800-777-2100', '0800-777-2100'),
            _buildPhoneLine('La Rioja: 0380-154250599', '0380-154250599'),
            _buildPhoneLine(
              'Corrientes: (0379) 423726 / 425795',
              '(0379) 423726',
            ),
            const SizedBox(height: 10),
            const Text(
              'y otras provincias con la línea 135',
              style: TextStyle(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPhoneLine(String label, String phoneNumber) {
    return GestureDetector(
      onTap: () => _handlePhoneNumberPress(phoneNumber),
      child: Padding(
        padding: const EdgeInsets.only(top: 5),
        child: Text(
          label,
          style: const TextStyle(fontSize: 16, color: Colors.blue),
        ),
      ),
    );
  }
}
