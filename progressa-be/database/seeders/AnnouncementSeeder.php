<?php

namespace Database\Seeders;

use App\Models\Announcement;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\DB;

class AnnouncementSeeder extends Seeder
{
    public function run(): void
    {
        $adminId = DB::table('users')->where('email', 'admin@gmail.com')->value('id');

        if (!$adminId) {
            return;
        }

        $announcements = [
            [
                'title' => 'Bienvenue à Progressa!',
                'body' => 'Nous sommes ravis de vous accueillir dans notre nouvelle plateforme.',
                'type' => 'info',
            ],
            [
                'title' => 'Réunion Parents-Profs',
                'body' => 'Une réunion aura lieu ce vendredi à 16h.',
                'type' => 'event',
            ],
            [
                'title' => 'Résultats des Examens',
                'body' => 'Les résultats du premier semestre sont désormais disponibles.',
                'type' => 'result',
            ],
        ];

        foreach ($announcements as $index => $data) {
            Announcement::updateOrCreate(
                ['type' => $data['type'], 'title' => $data['title']], // Using title as part of unique key since school_id is removed
                [
                    'user_id' => $adminId,
                    'body' => $data['body'],
                    'start_date' => now()->subDays($index),
                ]
            );
        }
    }
}
