<?php

namespace Database\Seeders;

use App\Models\Review;
use App\Models\User;
use App\Models\Service;
use Illuminate\Database\Seeder;

class ReviewSeeder extends Seeder
{
    public function run(): void
    {
        $users = User::all()->pluck('id')->toArray();
        $services = Service::all()->pluck('id')->toArray();

        $reviews = [
            // Service: basic (id 0)
            [
                'user_id' => 2, // Fitria Nur
                'service_id' => $services[0],
                'service_rating' => 5,
                'petugas_rating' => 5,
                'comment' => 'Petugasnya ramah, datang tepat waktu, dan kerjanya rapi. Recommended banget!',
            ],
            [
                'user_id' => 3, // Muhammad F
                'service_id' => $services[0],
                'service_rating' => 5,
                'petugas_rating' => 5,
                'comment' => 'Pelayanannya cepat dan hasilnya bersih banget! Kamar jadi lebih rapi dan nyaman. Makasih KostCare!',
            ],
            [
                'user_id' => 4, // Thytasnerra
                'service_id' => $services[0],
                'service_rating' => 4,
                'petugas_rating' => 4,
                'comment' => 'Lumayan banget, kamar jadi lebih bersih. Cuma agak lama sedikit, tapi masih oke kok!',
            ],
            // Service: deep (id 1)
            [
                'user_id' => 5, // Rina A.
                'service_id' => $services[1],
                'service_rating' => 5,
                'petugas_rating' => 5,
                'comment' => 'Sela-sela kamar yang biasanya kotor jadi bersih semua. Puas!',
            ],
            [
                'user_id' => 6, // Dimas P.
                'service_id' => $services[1],
                'service_rating' => 5,
                'petugas_rating' => 5,
                'comment' => 'Hasilnya rapi dan wangi. Petugasnya teliti.',
            ],
            [
                'user_id' => 7, // Salsa M.
                'service_id' => $services[1],
                'service_rating' => 4,
                'petugas_rating' => 4,
                'comment' => 'Bersih banget, tapi datangnya agak telat sedikit.',
            ],
            // Service: kamar_mandi (id 2)
            [
                'user_id' => 8, // Bagus T.
                'service_id' => $services[2],
                'service_rating' => 5,
                'petugas_rating' => 5,
                'comment' => 'Kerak di lantai hilang, kamar mandi jadi tidak bau lagi.',
            ],
            [
                'user_id' => 9, // Nadia R.
                'service_id' => $services[2],
                'service_rating' => 4,
                'petugas_rating' => 4,
                'comment' => 'Hasilnya bagus dan cepat selesai.',
            ],
            [
                'user_id' => 10, // Ardi S.
                'service_id' => $services[2],
                'service_rating' => 5,
                'petugas_rating' => 5,
                'comment' => 'Mantap, kamar mandi kos jadi seperti baru.',
            ],
            // Service: cuci_piring (id 3)
            [
                'user_id' => 5, // Rina A.
                'service_id' => $services[3],
                'service_rating' => 5,
                'petugas_rating' => 5,
                'comment' => 'Piring kotor menumpuk langsung beres. Sangat membantu saat sibuk kuliah.',
            ],
            [
                'user_id' => 6, // Dimas P.
                'service_id' => $services[3],
                'service_rating' => 4,
                'petugas_rating' => 4,
                'comment' => 'Bersih dan rapi, minyaknya hilang semua.',
            ],
            // Service: lipat (id 4)
            [
                'user_id' => 7, // Salsa M.
                'service_id' => $services[4],
                'service_rating' => 5,
                'petugas_rating' => 5,
                'comment' => 'Lemari jadi rapi, pakaian mudah dicari.',
            ],
            [
                'user_id' => 8, // Bagus T.
                'service_id' => $services[4],
                'service_rating' => 5,
                'petugas_rating' => 5,
                'comment' => 'Lipatannya rapi banget dan hemat ruang.',
            ],
            [
                'user_id' => 9, // Nadia R.
                'service_id' => $services[4],
                'service_rating' => 4,
                'petugas_rating' => 4,
                'comment' => 'Bagus, tinggal tambah pilihan kategori pakaian.',
            ],
            // Service: setrika (id 5)
            [
                'user_id' => 10, // Ardi S.
                'service_id' => $services[5],
                'service_rating' => 5,
                'petugas_rating' => 5,
                'comment' => 'Kemeja kerja jadi licin dan siap pakai.',
            ],
            [
                'user_id' => 2, // Fitria Nur
                'service_id' => $services[5],
                'service_rating' => 4,
                'petugas_rating' => 4,
                'comment' => 'Hasil setrikanya rapi, wanginya enak.',
            ],
            [
                'user_id' => 3, // Muhammad F
                'service_id' => $services[5],
                'service_rating' => 5,
                'petugas_rating' => 5,
                'comment' => 'Cepat dan rapi, sangat membantu.',
            ],
        ];

        foreach ($reviews as $reviewData) {
            Review::create($reviewData);
        }
    }
}