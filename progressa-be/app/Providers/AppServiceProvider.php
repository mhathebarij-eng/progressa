<?php

namespace App\Providers;

use Illuminate\Support\ServiceProvider;
use App\Models\Exam;
use App\Models\Holiday;
use App\Models\Announcement;
use App\Models\Grade;
use App\Models\Attendance;
use App\Observers\ExamObserver;
use App\Observers\HolidayObserver;
use App\Observers\AnnouncementObserver;
use App\Observers\GradeObserver;
use App\Observers\TimetableObserver;
use App\Observers\AttendanceObserver;
use App\Models\Timetable;

class AppServiceProvider extends ServiceProvider
{
    /**
     * Register any application services.
     */
    public function register(): void
    {
        //
    }

    public function boot(): void
    {
        Exam::observe(ExamObserver::class);
        Holiday::observe(HolidayObserver::class);
        Announcement::observe(AnnouncementObserver::class);
        Grade::observe(GradeObserver::class);
        Timetable::observe(TimetableObserver::class);
        Attendance::observe(AttendanceObserver::class);
    }
}
