<?php

namespace App\Observers;

use App\Models\Timetable;
use App\Models\User;
use App\Services\FcmService;
use Illuminate\Support\Facades\DB;

class TimetableObserver
{
    /**
     * Handle the Timetable "created" event.
     * Send push to teachers, students (enrolled in the class), and their parents.
     */
    public function created(Timetable $timetable): void
    {
        $this->notifyAboutTimetable($timetable, 'Nouvel emploi du temps');
    }

    /**
     * Handle the Timetable "updated" event.
     */
    public function updated(Timetable $timetable): void
    {
        $this->notifyAboutTimetable($timetable, 'Emploi du temps modifié');
    }

    private function notifyAboutTimetable(Timetable $timetable, string $title): void
    {
        $timetable->load(['subject', 'schoolClass', 'teacher']);

        $subjectName = $timetable->subject ? ($timetable->subject->name ?? 'Matière') : 'Matière';

        $className = $timetable->schoolClass ? ($timetable->schoolClass->name ?? 'Classe') : 'Classe';

        $day = $timetable->day_of_week;
        $body = "{$subjectName} - {$className} ({$day} {$timetable->start_time} - {$timetable->end_time})";

        $fcm = new FcmService();
        $data = [
            'type' => 'timetable',
            'timetable_id' => (string) $timetable->id,
        ];

        // Notify the teacher
        if ($timetable->teacher) {
            $fcm->sendToUser($timetable->teacher, $title, $body, $data);
        }

        // Notify students enrolled in the class and their parents
        if ($timetable->schoolClass) {
            $students = User::whereHas('enrollments', function ($q) use ($timetable) {
                $q->where('school_class_id', $timetable->school_class_id);
            })->get();

            if ($students->isNotEmpty()) {
                $fcm->sendToUsers($students, $title, $body, $data);

                // Collect all parents of enrolled students
                $parentIds = DB::table('parent_student')
                    ->whereIn('student_id', $students->pluck('id'))
                    ->pluck('parent_id')
                    ->unique();

                if ($parentIds->isNotEmpty()) {
                    $parents = User::whereIn('id', $parentIds)->get();
                    $fcm->sendToUsers($parents, $title, $body, $data);
                }
            }
        }
    }
}
