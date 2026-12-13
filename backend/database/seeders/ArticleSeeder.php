<?php

namespace Database\Seeders;

use App\Models\Article;
use Illuminate\Database\Seeder;

class ArticleSeeder extends Seeder
{
    public function run(): void
    {
        $articles = [
            [
                'title' => '5 Tips Menjaga Kamar Kos Tetap Bersih',
                'source' => 'IDN Times',
                'url' => 'https://www.idntimes.com/life/diy/5-kebiasaan-bikin-kamar-kost-selalu-bersih-mudah-diterapkan-01-thffs-1nv7r9',
                'summary' => 'Lima kebiasaan ringan untuk menjaga kamar kos tetap bersih, seperti merapiki tempat tidur tiap pagi, mencuci alat makan setiap hari, mengelap meja belajar, dan deep cleaning seminggu sekali.',
                'image' => 'article_1.jpg',
                'sort' => 1,
            ],
            [
                'title' => 'Cara Merapikan Pakaian Anak Kos',
                'source' => 'Hipwee',
                'url' => 'https://www.hipwee.com/list/5-cara-merapikan-pakaian-ala-anak-kos/',
                'summary' => 'Lima tips menjaga dan merawat pakaian agar tetap bersih dan rapi, dimulai dari melipat pakaian yang akan dipakai kembali.',
                'image' => 'article_2.jpg',
                'sort' => 2,
            ],
            [
                'title' => 'Anak Kos, Begini Cara Bersihkan Kamar dengan Mudah',
                'source' => 'Medcom.id',
                'url' => 'https://www.medcom.id/properti/tips-properti/zNPO917K-anak-kos-begini-cara-bersihkan-kamar-dengan-mudah',
                'summary' => 'Panduan membersihkan kamar kos langkah demi langkah: merapiki tempat tidur, membersihkan debu, menyapu dan mengepel, serta membersihkan meja. Artikel ini mengutip The Spruce.',
                'image' => 'article_3.jpg',
                'sort' => 3,
            ],
            [
                'title' => '5 Tips Mengatur Kamar Kos Kecil agar Terasa Luas',
                'source' => 'IDN Times',
                'url' => 'https://www.idntimes.com/life/diy/5-tips-mengatur-kamar-kos-kecil-agar-terasa-luas-kerapian-dijaga-01-p2bmt-ktbdw2',
                'summary' => 'Tips membuat kamar kos yang sempit terasa lebih luas dan nyaman, termasuk mengosongkan lantai dan membiasakan merapiki barang serta sampah.',
                'image' => 'article_4.jpg',
                'sort' => 4,
            ],
        ];

        foreach ($articles as $articleData) {
            Article::create($articleData);
        }
    }
}