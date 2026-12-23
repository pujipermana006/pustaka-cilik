import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../state/adventure_book.dart';
import '../theme/app_theme.dart';

class WeeklyReport extends StatelessWidget {
  const WeeklyReport({super.key, required this.book});
  final AdventureBook book;
  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final text = Theme.of(context).textTheme;
    return ListenableBuilder(
      listenable: book,
      builder: (_, _) {
        final today = DateTime.now();
        final days = [
          for (int i = 6; i >= 0; i--)
            DateTime(today.year, today.month, today.day - i),
        ];
        final totals = [
          for (final day in days) book.value('day.${dayKey(day)}'),
        ];
        final peak = totals.fold<int>(1, math.max);
        final skills = {
          'Membaca': book.value('skill.baca'),
          'Menulis': book.value('skill.tulis'),
          'Berhitung': book.value('skill.hitung'),
        };
        final focus = skills.keys.reduce(
          (a, b) => skills[a]! <= skills[b]! ? a : b,
        );
        return Container(
          padding: const EdgeInsets.all(18),
          decoration: AppTheme.paper(p),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Tujuh hari terakhir', style: text.titleLarge),
              const Text('Tantangan selesai per hari'),
              const SizedBox(height: 14),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (int i = 0; i < 7; i++)
                    Expanded(
                      child: Semantics(
                        label:
                            '${days[i].day}/${days[i].month}, ${totals[i]} tantangan',
                        excludeSemantics: true,
                        child: Column(
                          children: [
                            FittedBox(child: Text('${totals[i]}')),
                            Container(
                              height: 4 + totals[i] / peak * 70,
                              width: 18,
                              decoration: BoxDecoration(
                                color: totals[i] == 0
                                    ? p.controlBorder
                                    : i == 6
                                    ? p.mangoShadow
                                    : p.junglePrimary,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                            FittedBox(
                              child: Text(
                                [
                                  'Sen',
                                  'Sel',
                                  'Rab',
                                  'Kam',
                                  'Jum',
                                  'Sab',
                                  'Min',
                                ][days[i].weekday - 1],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              const Divider(height: 30),
              Text('Latihan yang selesai', style: text.titleMedium),
              for (final entry in skills.entries)
                Text('${entry.key} · ${entry.value}'),
              Text(
                'Dihitung sejak fitur ini aktif. Angka menunjukkan jumlah latihan, bukan nilai kemampuan.',
                style: text.bodySmall,
              ),
              const SizedBox(height: 12),
              Text(switch (focus) {
                'Menulis' =>
                  'Coba tulis huruf pertama nama anak di atas pasir bersama.',
                'Berhitung' =>
                  'Ajak anak menghitung sendok saat menata meja makan.',
                _ =>
                  'Ajak anak mencari tiga benda di rumah yang bunyinya diawali huruf yang sama.',
              }),
              const Divider(height: 30),
              Text('Waktu bermain hari ini', style: text.titleMedium),
              Text(
                '${book.seconds ~/ 60} menit ${book.seconds % 60} detik di dalam aktivitas. Pengingat istirahat setiap 15 menit.',
              ),
              Wrap(
                spacing: 6,
                children: [
                  for (final n in [0, 15, 30, 45, 60])
                    ChoiceChip(
                      label: Text(n == 0 ? 'Tanpa batas' : '$n menit'),
                      selected: book.limit == n,
                      onSelected: (_) => book.setValue('limit', n),
                    ),
                ],
              ),
              if (book.locked)
                const Text(
                  'Waktu habis. Permainan dibuka lagi besok atau setelah batas diubah.',
                ),
            ],
          ),
        );
      },
    );
  }
}
