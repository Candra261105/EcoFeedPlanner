<?php

namespace Database\Seeders;

use App\Models\FeedFormula;
use App\Models\FeedIngredient;
use App\Models\FeedSimulation;
use App\Models\GrowthLog;
use App\Models\Pond;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Carbon;

class DatabaseSeeder extends Seeder
{
    public function run(): void
    {
        $user = User::firstOrCreate(
            ['email' => 'demo@ecofeed.test'],
            ['name' => 'Rina Pembudidaya', 'password' => 'password123'],
        );

        $pondA = Pond::firstOrCreate(
            ['user_id' => $user->id, 'pond_name' => 'Kolam A - Nila Merah'],
            [
                'fish_type' => 'Nila Merah', 'fish_count' => 1200, 'fish_age' => 45,
                'average_weight' => 185, 'target_harvest_day' => 120,
                'estimated_price_per_kg' => 32000,
            ],
        );
        $pondB = Pond::firstOrCreate(
            ['user_id' => $user->id, 'pond_name' => 'Kolam B - Lele Sangkuriang'],
            [
                'fish_type' => 'Lele Sangkuriang', 'fish_count' => 800, 'fish_age' => 30,
                'average_weight' => 120, 'target_harvest_day' => 90,
                'estimated_price_per_kg' => 26000,
            ],
        );

        $bahan = [
            ['Dedak Halus', 'Energi', 3500, 'Beras lokal', 'Tersedia', 'Energi dasar, protein kasar sekitar 11-13%.'],
            ['Ampas Tahu', 'Protein', 2500, 'Pabrik tahu sekitar', 'Tersedia', 'Protein nabati, mudah menggumpal; gunakan segar.'],
            ['Jagung Giling', 'Energi', 5000, 'Kios pakan', 'Tersedia', 'Sumber karbohidrat, protein kasar sekitar 8-9%.'],
            ['Tepung Ikan', 'Protein', 12000, 'Nelayan pesisir', 'Terbatas', 'Protein tinggi; harga dan mutu bervariasi antarpemasok.'],
            ['Daun Kelor', 'Hijauan', 6000, 'Kebun warga', 'Tersedia', 'Hijauan berprotein; perlu dikeringkan sebelum digiling.'],
        ];
        foreach ($bahan as [$nama, $kategori, $harga, $sumber, $ketersediaan, $catatan]) {
            FeedIngredient::firstOrCreate(
                ['user_id' => $user->id, 'name' => $nama],
                [
                    'category' => $kategori, 'price_per_kg' => $harga,
                    'source_type' => 'lokal', 'source_name' => $sumber,
                    'availability' => $ketersediaan, 'nutrition_note' => $catatan,
                ],
            );
        }

        $formula = FeedFormula::firstOrCreate(
            ['user_id' => $user->id, 'formula_name' => 'Campuran Hemat 28% Protein'],
            [
                'ingredients' => [
                    ['nama' => 'Dedak Halus', 'persen' => 30],
                    ['nama' => 'Ampas Tahu', 'persen' => 25],
                    ['nama' => 'Jagung Giling', 'persen' => 20],
                    ['nama' => 'Tepung Ikan', 'persen' => 15],
                    ['nama' => 'Daun Kelor', 'persen' => 10],
                ],
                'total_cost_per_kg' => 8400,
            ],
        );

        $simulasi = [
            [$pondA, 'Nila Merah', 1200, 185, 3.0, 7200, 15000, 32, 9960],
            [$pondB, 'Lele Sangkuriang', 800, 120, 3.5, 6500, 14000, 26, 13200],
        ];
        foreach ($simulasi as [$pond, $jenis, $jumlah, $bobot, $persen, $hargaCampuran, $hargaPabrik, $harian, $bulanan]) {
            $biomass = $jumlah * $bobot / 1000;
            $dailyFeed = $biomass * $persen / 100;
            $pabrik = $dailyFeed * $hargaPabrik;
            $alternatif = $dailyFeed * $hargaCampuran;
            FeedSimulation::firstOrCreate(
                ['user_id' => $user->id, 'pond_id' => $pond->id],
                [
                    'pond_name' => $pond->pond_name, 'formula_id' => $formula->id,
                    'formula_name' => $formula->formula_name,
                    'daily_feed_kg' => round($dailyFeed, 2),
                    'factory_feed_price' => $hargaPabrik,
                    'alternative_feed_price' => $hargaCampuran,
                    'daily_saving' => round($pabrik - $alternatif, 2),
                    'monthly_saving' => round(($pabrik - $alternatif) * 30, 2),
                ],
            );
        }

        $logs = [
            [$pondA, 28, 96, 1190, 104.0, 9.8],
            [$pondA, 36, 142, 1182, 150.0, 12.0],
            [$pondA, 45, 185, 1176, 196.0, 12.4],
            [$pondB, 20, 62, 792, 70.0, 8.6],
            [$pondB, 30, 120, 786, 96.0, 10.2],
        ];
        foreach ($logs as [$pond, $hari, $bobot, $hidup, $pakan, $fcr]) {
            $tanggal = Carbon::today()->subDays(45 - $hari);
            GrowthLog::firstOrCreate(
                ['user_id' => $user->id, 'pond_id' => $pond->id, 'log_date' => $tanggal->toDateString()],
                [
                    'pond_name' => $pond->pond_name, 'formula_id' => $formula->id,
                    'formula_name' => $formula->formula_name,
                    'average_weight' => $bobot, 'alive_fish_count' => $hidup,
                    'total_feed_used' => $pakan,
                    'biomass' => round($hidup * $bobot / 1000, 2),
                    'fcr' => $fcr, 'note' => 'Pencatatan mingguan sampel 30 ekor.',
                ],
            );
        }
    }
}
