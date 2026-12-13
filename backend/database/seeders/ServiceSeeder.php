<?php

namespace Database\Seeders;

use App\Models\Service;
use App\Models\ServiceInclusion;
use App\Models\Addon;
use Illuminate\Database\Seeder;

class ServiceSeeder extends Seeder
{
    public function run(): void
    {
        $services = [
            [
                'slug' => 'basic',
                'name' => 'Basic Clean',
                'category' => 'cleaning',
                'short_desc' => 'Pembersihan standar untuk kamar bersih dan rapi',
                'detail_desc' => 'Pembersihan menyeluruh untuk kamar lebih higienis dan nyaman.',
                'price' => 75000,
                'unit' => 'kamar',
                'image' => 'service_basic_clean.jpg',
                'includes' => [
                    'Membersihkan lantai & permukaan',
                    'Merapikan tempat tidur',
                    'Membuang sampah',
                ],
                'addons' => [
                    ['name' => 'Vacuum Cleaner', 'price' => 30000],
                    ['name' => 'Merapikan Barang Kos', 'price' => 20000],
                ],
            ],
            [
                'slug' => 'deep',
                'name' => 'Deep Clean',
                'category' => 'cleaning',
                'short_desc' => 'Pembersihan menyeluruh hingga sela ruangan agar lebih higienis',
                'detail_desc' => 'Pembersihan mendalam hingga sudut dan sela ruangan yang jarang terjangkau.',
                'price' => 120000,
                'unit' => 'kamar',
                'image' => 'service_deep_clean.jpg',
                'includes' => [
                    'Membersihkan sudut dan sela ruangan',
                    'Membersihkan debu pada furnitur',
                    'Mengepel dan menyedot lantai',
                    'Membuang sampah',
                ],
                'addons' => [
                    ['name' => 'Vacuum Cleaner', 'price' => 30000],
                    ['name' => 'Semprot Disinfektan', 'price' => 25000],
                ],
            ],
            [
                'slug' => 'kamar_mandi',
                'name' => 'Kamar Mandi',
                'category' => 'cleaning',
                'short_desc' => 'Mengangkat kerak dan noda agar bebas bau',
                'detail_desc' => 'Pembersihan kamar mandi dari kerak, noda, dan bau tidak sedap.',
                'price' => 60000,
                'unit' => 'kamar mandi',
                'image' => 'service_kamar_mandi.jpg',
                'includes' => [
                    'Menyikat lantai dan dinding',
                    'Membersihkan kloset dan wastafel',
                    'Menghilangkan kerak dan noda',
                ],
                'addons' => [
                    ['name' => 'Semprot Disinfektan', 'price' => 25000],
                ],
            ],
            [
                'slug' => 'cuci_piring',
                'name' => 'Cuci Piring',
                'category' => 'cleaning',
                'short_desc' => 'Membersihkan alat makan dari sisa makanan dan minyak',
                'detail_desc' => 'Mencuci alat makan dan dapur kecil sampai bersih dan bebas minyak.',
                'price' => 30000,
                'unit' => 'sesi',
                'image' => 'service_cuci_piring.jpg',
                'includes' => [
                    'Mencuci piring, gelas, dan sendok',
                    'Membersihkan wastafel cuci',
                    'Merapikan rak piring',
                ],
                'addons' => [
                    ['name' => 'Membersihkan Kompor', 'price' => 20000],
                ],
            ],
            [
                'slug' => 'lipat',
                'name' => 'Lipat Pakaian',
                'category' => 'laundry',
                'short_desc' => 'Merapikan pakaian agar tertata dan hemat ruang',
                'detail_desc' => 'Pakaian dilipat rapi dan ditata supaya lemari lebih lega.',
                'price' => 25000,
                'unit' => 'keranjang',
                'image' => 'service_lipat_pakaian.jpg',
                'includes' => [
                    'Melipat pakaian dengan rapi',
                    'Memilah berdasarkan jenis',
                    'Menata di lemari',
                ],
                'addons' => [
                    ['name' => 'Pewangi Pakaian', 'price' => 10000],
                ],
            ],
            [
                'slug' => 'setrika',
                'name' => 'Setrika Pakaian',
                'category' => 'laundry',
                'short_desc' => 'Melicinkan pakaian kusut agar siap dipakai',
                'detail_desc' => 'Pakaian disetrika sampai licin dan dilipat siap pakai.',
                'price' => 35000,
                'unit' => 'keranjang',
                'image' => 'service_setrika.jpg',
                'includes' => [
                    'Menyetrika pakaian hingga licin',
                    'Melipat setelah disetrika',
                ],
                'addons' => [
                    ['name' => 'Pewangi Pakaian', 'price' => 10000],
                ],
            ],
        ];

        foreach ($services as $serviceData) {
            $service = Service::create([
                'slug' => $serviceData['slug'],
                'name' => $serviceData['name'],
                'category' => $serviceData['category'],
                'short_desc' => $serviceData['short_desc'],
                'detail_desc' => $serviceData['detail_desc'],
                'price' => $serviceData['price'],
                'unit' => $serviceData['unit'],
                'image' => $serviceData['image'],
            ]);

            // Create inclusions
            foreach ($serviceData['includes'] as $index => $text) {
                ServiceInclusion::create([
                    'service_id' => $service->id,
                    'text' => $text,
                    'sort' => $index,
                ]);
            }

            // Create addons
            foreach ($serviceData['addons'] as $index => $addonData) {
                Addon::create([
                    'service_id' => $service->id,
                    'name' => $addonData['name'],
                    'price' => $addonData['price'],
                ]);
            }
        }
    }
}