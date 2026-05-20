<?php

namespace Database\Seeders;

use App\Models\User;
use DB;
use Illuminate\Database\Seeder;
use Illuminate\Support\Str;

class NotificationSeeder extends Seeder
{
    public function run(): void
    {
        $admin = User::where('email', 'admin@gmail.com')->first();
        $teacher = User::where('email', 'teacher1@gmail.com')->first();
        $parent = User::where('email', 'parent1@gmail.com')->first();

        if ($admin) {
            $this->createNotification($admin, [
                'title' => 'Bienvenue dans Progressa Primaire',
                'message' => 'Le portail pour l\'école primaire est maintenant ouvert.',
                'type' => 'system',
            ]);
        }

        if ($teacher) {
            $this->createNotification($teacher, [
                'title' => 'Nouveau planning d\'Éveil',
                'message' => 'Le planning des expériences pour la 1ère année a été mis à jour.',
                'type' => 'info',
            ]);
        }

        if ($parent) {
            $this->createNotification($parent, [
                'title' => 'Note d\'Éveil Scientifique',
                'message' => 'La note de votre enfant en Éveil Scientifique est disponible.',
                'type' => 'grade',
            ]);
        }
    }

    private function createNotification(User $user, array $data)
    {
        DB::table('notifications')->insert([
            'id' => Str::uuid(),
            'type' => 'App\Notifications\SimpleNotification',
            'notifiable_type' => 'App\Models\User',
            'notifiable_id' => $user->id,
            'data' => json_encode($data),
            'created_at' => now(),
            'updated_at' => now(),
        ]);
    }
}
