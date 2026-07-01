import 'package:flutter/material.dart';

import '../widgets/section_card.dart';

class EducationScreen extends StatelessWidget {
  const EducationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    const faqs = [
      {
        'q': 'What is the difference between PCOD and PCOS?',
        'a': 'PCOD is a milder ovarian condition with immature follicles. PCOS is a broader hormonal and metabolic syndrome.'
      },
      {
        'q': 'Can PCOD progress to PCOS?',
        'a': 'Yes. Without lifestyle management, PCOD can progress to PCOS.'
      },
      {
        'q': 'Can PCOD be reversed?',
        'a': 'PCOD often responds well to sustained lifestyle changes.'
      },
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Education')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('PCOD and PCOS Overview', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text(
            'PCOD is a milder ovarian condition, while PCOS is a complex hormonal and metabolic syndrome. Both benefit from early detection and lifestyle changes.',
            style: TextStyle(fontSize: 12),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Quick Comparison',
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('PCOD: milder, often lifestyle reversible.', style: TextStyle(fontSize: 12)),
                Text('PCOS: hormonal and metabolic syndrome.', style: TextStyle(fontSize: 12)),
                Text('PCOS often involves insulin resistance.', style: TextStyle(fontSize: 12)),
              ],
            ),
          ),
          const SizedBox(height: 8),
          ...faqs.map((faq) => SectionCard(
                title: faq['q']!,
                child: Text(faq['a']!, style: const TextStyle(fontSize: 12)),
              )),
          const SizedBox(height: 12),
          SectionCard(
            title: 'When to See a Doctor',
            child: const Text(
              'Seek medical care for severe pain, long gaps between periods, or heavy bleeding. This app does not replace medical advice.',
              style: TextStyle(fontSize: 12),
            ),
          ),
        ],
      ),
    );
  }
}
