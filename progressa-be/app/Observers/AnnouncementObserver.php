<?php

namespace App\Observers;

use App\Models\Announcement;
use App\Services\FcmService;

class AnnouncementObserver
{
    /**
     * Handle the Announcement "created" event.
     * Send push notification to ALL users.
     */
    public function created(Announcement $announcement): void
    {
        // Don't send push for auto-generated announcements (e.g., from ExamObserver)
        if ($announcement->announcable_type) {
            return;
        }

        $titleFr = $announcement->title ?? 'Nouvelle annonce';

        $bodyFr = $announcement->body ?? '';

        // Trim body for push notification
        $bodyFr = mb_substr(strip_tags($bodyFr), 0, 100);

        $fcm = new FcmService();
        $fcm->sendToAll(
            $titleFr,
            $bodyFr,
            [
                'type' => 'announcement',
                'announcement_id' => (string) $announcement->id,
            ]
        );
    }
}
