<?php

namespace App\Observers;

use App\Models\Exam;
use App\Models\User;
use App\Models\Announcement;
use App\Services\FcmService;
use Carbon\Carbon;
use Illuminate\Support\Facades\DB;

class ExamObserver
{
    /**
     * Handle the Exam "created" event.
     */
    public function created(Exam $exam): void
    {
        $exam->load('subject');

        $examTitleFr = $exam->title ?? '';

        $subjectNameFr = $exam->subject ? ($exam->subject->name ?? 'Matière') : 'Matière';

        Announcement::create([
            'title' => 'Nouvel Examen: '.($examTitleFr ?: 'Examen'),
            'body' => 'Un nouvel examen de '.($subjectNameFr).' a été programmé le '.$exam->date->format('d/m/Y').' à '.$exam->start_time.'.',
            'user_id' => auth()->id() ?? 1,
            'school_class_id' => $exam->school_class_id,
            'type' => 'exam',
            'start_date' => now(),
            'end_date' => Carbon::parse($exam->date->format('Y-m-d').' '.$exam->end_time),
            'priority' => 'urgent',
            'announcable_id' => $exam->id,
            'announcable_type' => Exam::class,
        ]);

        // Send push notification to teachers, students, and parents
        $title = 'Nouvel Examen: ' . ($examTitleFr ?: 'Examen');
        $body = 'Examen de ' . ($subjectNameFr) . ' le ' . $exam->date->format('d/m/Y') . ' à ' . $exam->start_time;
        $data = ['type' => 'exam', 'exam_id' => (string) $exam->id];

        $fcm = new FcmService();

        // Notify teacher who teaches this subject in this class
        if ($exam->user_id) {
            $teacher = User::find($exam->user_id);
            if ($teacher) {
                $fcm->sendToUser($teacher, $title, $body, $data);
            }
        }

        // Notify students enrolled in the class and their parents
        $students = User::whereHas('enrollments', function ($q) use ($exam) {
            $q->where('school_class_id', $exam->school_class_id);
        })->get();

        if ($students->isNotEmpty()) {
            $fcm->sendToUsers($students, $title, $body, $data);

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

    /**
     * Handle the Exam "updated" event.
     */
    public function updated(Exam $exam): void
    {
        $exam->load('subject');

        $examTitleFr = $exam->title ?? '';

        $subjectNameFr = $exam->subject ? ($exam->subject->name ?? 'Matière') : 'Matière';

        Announcement::where('announcable_id', $exam->id)
            ->where('announcable_type', Exam::class)
            ->update([
                'title' => 'Mise à jour Examen: '.($examTitleFr ?: 'Examen'),
                'body' => 'L\'examen de '.($subjectNameFr).' du '.$exam->date->format('d/m/Y').' a été mis à jour.',
                'school_class_id' => $exam->school_class_id,
                'end_date' => Carbon::parse($exam->date->format('Y-m-d').' '.$exam->end_time),
            ]);
    }

    /**
     * Handle the Exam "deleted" event.
     */
    public function deleted(Exam $exam): void
    {
        Announcement::where('announcable_id', $exam->id)
            ->where('announcable_type', Exam::class)
            ->delete();
    }

    /**
     * Handle the Exam "restored" event.
     */
    public function restored(Exam $exam): void
    {
        //
    }

    /**
     * Handle the Exam "force deleted" event.
     */
    public function forceDeleted(Exam $exam): void
    {
        //
    }
}
