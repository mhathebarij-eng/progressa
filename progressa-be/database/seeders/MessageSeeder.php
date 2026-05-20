<?php

namespace Database\Seeders;

use App\Models\Conversation;
use App\Models\Message;
use App\Models\User;
use Illuminate\Database\Seeder;

class MessageSeeder extends Seeder
{
    public function run(): void
    {
        $admin = User::where('email', 'admin@gmail.com')->first();
        $teacher = User::where('email', 'teacher1@gmail.com')->first();
        $parent = User::where('email', 'parent1@gmail.com')->first();

        if (! $admin || ! $teacher || ! $parent) {
            return;
        }

        // 1. Admin <-> Teacher
        $conv1 = Conversation::updateOrCreate(
            [
                'user_one_id' => min($admin->id, $teacher->id),
                'user_two_id' => max($admin->id, $teacher->id),
            ]
        );

        $messages1 = [
            ['sender_id' => $admin->id, 'body' => 'Bonjour Mehdi, avez-vous préparé le matériel pour l\'Éveil Scientifique ?'],
            ['sender_id' => $teacher->id, 'body' => 'Bonjour Anis, oui tout est prêt dans la salle de ressources.'],
            ['sender_id' => $admin->id, 'body' => 'Parfait, merci.'],
        ];

        foreach ($messages1 as $msg) {
            Message::firstOrCreate([
                'conversation_id' => $conv1->id,
                'sender_id' => $msg['sender_id'],
                'body' => $msg['body'],
            ]);
        }

        // 2. Teacher <-> Parent
        $conv2 = Conversation::updateOrCreate(
            [
                'user_one_id' => min($teacher->id, $parent->id),
                'user_two_id' => max($teacher->id, $parent->id),
            ]
        );

        $messages2 = [
            ['sender_id' => $parent->id, 'body' => 'Bonjour Monsieur, comment se passe l\'adaptation d\'Adam en 1ère année ?'],
            ['sender_id' => $teacher->id, 'body' => 'Bonjour M. Mansour. Adam est très curieux et s\'est déjà fait beaucoup d\'amis.'],
            ['sender_id' => $parent->id, 'body' => 'C\'est rassurant, merci beaucoup.'],
        ];

        foreach ($messages2 as $msg) {
            Message::firstOrCreate([
                'conversation_id' => $conv2->id,
                'sender_id' => $msg['sender_id'],
                'body' => $msg['body'],
            ]);
        }
    }
}
