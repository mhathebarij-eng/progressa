<?php

namespace App\Observers;

use App\Models\Grade;
use App\Models\User;
use App\Services\FcmService;

class GradeObserver
{
    /**
     * Handle the Grade "created" event.
     * Send push notification to the student AND their parents.
     */
    public function created(Grade $grade): void
    {
        $grade->load(['student', 'subject']);

        $subjectName = $grade->subject ? ($grade->subject->name ?? 'Matière') : 'Matière';

        $title = 'Nouvelle Note';
        $body = "Une note de {$grade->score}/20 a été enregistrée en {$subjectName}.";

        $fcm = new FcmService();

        // Notify the student
        if ($grade->student) {
            $fcm->sendToUser($grade->student, $title, $body, [
                'type' => 'grade',
                'grade_id' => (string) $grade->id,
            ]);

            // Notify the student's parents
            $parents = $grade->student->parents;
            if ($parents->isNotEmpty()) {
                $studentName = $grade->student->first_name . ' ' . $grade->student->last_name;
                $parentTitle = 'Nouvelle Note';
                $parentBody = "{$studentName} a reçu {$grade->score}/20 en {$subjectName}.";

                $fcm->sendToUsers($parents, $parentTitle, $parentBody, [
                    'type' => 'grade',
                    'grade_id' => (string) $grade->id,
                ]);
            }
        }
    }
}
