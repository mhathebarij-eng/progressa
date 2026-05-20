<?php

namespace App\Observers;

use App\Models\Holiday;
use App\Models\Announcement;
use App\Services\FcmService;
use Carbon\Carbon;

class HolidayObserver
{
    /**
     * Handle the Holiday "created" event.
     */
    public function created(Holiday $holiday): void
    {
        $title = 'Alerte Vacances : ' . $holiday->name;
        $body = ($holiday->description ?? 'L\'école sera fermée') . ' le ' . $holiday->date->format('l j F Y') . '.';

        Announcement::create([
            'title' => $title,
            'body' => $body,
            'user_id' => 1,
            'type' => 'holiday',
            'start_date' => Carbon::parse($holiday->date)->subDays(7)->startOfDay(),
            'end_date' => Carbon::parse($holiday->date)->endOfDay(),
            'priority' => 'normal',
            'announcable_id' => $holiday->id,
            'announcable_type' => Holiday::class,
        ]);

        // Send push notification to all users
        $fcm = new FcmService();
        $fcm->sendToAll($title, $body, [
            'type' => 'holiday',
            'holiday_id' => (string) $holiday->id,
        ]);
    }

    /**
     * Handle the Holiday "updated" event.
     */
    public function updated(Holiday $holiday): void
    {
        $title = 'Mise à jour Vacances : ' . $holiday->name;
        $body = ($holiday->description ?? 'L\'école sera fermée') . ' le ' . $holiday->date->format('l j F Y') . '.';

        Announcement::where('announcable_id', $holiday->id)
            ->where('announcable_type', Holiday::class)
            ->update([
                'title' => $title,
                'body' => $body,
                'start_date' => Carbon::parse($holiday->date)->subDays(7)->startOfDay(),
                'end_date' => Carbon::parse($holiday->date)->endOfDay(),
            ]);
    }

    /**
     * Handle the Holiday "deleted" event.
     */
    public function deleted(Holiday $holiday): void
    {
        Announcement::where('announcable_id', $holiday->id)
            ->where('announcable_type', Holiday::class)
            ->delete();
    }

    /**
     * Handle the Holiday "restored" event.
     */
    public function restored(Holiday $holiday): void
    {
        //
    }

    /**
     * Handle the Holiday "force deleted" event.
     */
    public function forceDeleted(Holiday $holiday): void
    {
        //
    }
}
