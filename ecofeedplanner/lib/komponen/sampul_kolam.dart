import 'package:flutter/material.dart';

class SampulKolam extends StatelessWidget {
  const SampulKolam({super.key, required this.height, this.ringkas = false});
  final double height;
  final bool ringkas;

  @override
  Widget build(BuildContext context) => Container(
    height: height,
    clipBehavior: Clip.antiAlias,
    decoration: BoxDecoration(borderRadius: BorderRadius.circular(24)),
    child: Stack(fit: StackFit.expand, children: [
      Image.asset('assets/images/kolam.jpg', fit: BoxFit.cover),
      const ColoredBox(color: Color(0x80132F28)),
      Padding(
        padding: EdgeInsets.all(ringkas ? 24 : 36),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.waves, color: Color(0xFFE0F3A0), size: 28),
            SizedBox(width: 10),
            Text('EcoFeed Planner', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800)),
          ]),
          const Spacer(),
          Text(ringkas ? 'Pakan terukur.\nKolam lebih terpantau.' : 'Rawat kolam.\nRencanakan pakan.\nTumbuh lebih baik.',
            style: TextStyle(fontSize: ringkas ? 27 : 42, fontWeight: FontWeight.w800, height: 1.15, color: Colors.white)),
          const SizedBox(height: 12),
          Text(ringkas ? 'Catat hari ini, evaluasi untuk siklus berikutnya.' : 'Ruang kerja sederhana untuk pembudidaya ikan.',
            style: const TextStyle(color: Color(0xFFE5EDDC), height: 1.6)),
        ]),
      ),
    ]),
  );
}
