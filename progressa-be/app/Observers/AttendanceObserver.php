<?php

namespace App\Observers;

use App\Models\Attendance;
use App\Models\User;
use App\Services\FcmService;
use Carbon\Carbon;

class AttendanceObserver
{
    /**
     * Handle the Attendance "created" event.
     */
    public function created(Attendance $attendance): void
    {
        $this->notifyParentIfAbsent($attendance);
    }

    /**
     * Handle the Attendance "updated" event.
     */
    public function updated(Attendance $attendance): void
    {
        $this->notifyParentIfAbsent($attendance);
    }

    /**
     * Notify parents if the student is marked as absent.
     */
    private function notifyParentIfAbsent(Attendance $attendance): void
    {
        // Only notify if status is 'absent'
        if ($attendance->status !== 'absent') {
            return;
        }

        $attendance->load(['student', 'schoolClass']);

        if (!$attendance->student) {
            return;
        }

        $studentName = $attendance->student->first_name . ' ' . $attendance->student->last_name;
        $date = Carbon::parse($attendance->date)->format('d/m/Y');
        
        $title = 'Alerte Absence';
        $body = "Votre enfant {$studentName} a été marqué(e) absent(e) le {$date}.";

        $fcm = new FcmService();

        // Get student's parents
        $parents = $attendance->student->parents;

        if ($parents->isNotEmpty()) {
            $fcm->sendToUsers($parents, $title, $body, [
                'type' => 'attendance',
                'student_id' => (string) $attendance->student_id,
                'date' => $attendance->date,
                'status' => 'absent',
            ]);
        }
    }
}
