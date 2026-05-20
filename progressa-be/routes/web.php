<?php

use App\Mail\AttendanceAlertMail;
use App\Mail\GradePostedMail;
use App\Mail\PasswordResetCodeMail;
use App\Mail\WelcomeEmail;
use App\Models\Attendance;
use App\Models\Grade;
use App\Models\User;
use Illuminate\Support\Facades\Route;

if (app()->isLocal()) {
    Route::get('/preview/mail/reset-password', function () {
        return new PasswordResetCodeMail('123456');
    });

    Route::get('/preview/mail/welcome', function () {
        $user = User::whereHas('role', fn ($q) => $q->where('slug', 'student'))->first();
        if (! $user) {
            return 'No student found';
        }

        return new WelcomeEmail($user, 'password123', 'http://localhost:3000/login');
    });

    Route::get('/preview/mail/grade', function () {
        $grade = Grade::with(['exam.subject', 'student'])->first();
        if (! $grade) {
            return 'No grade found';
        }

        return new GradePostedMail($grade->student, $grade, 'http://localhost:3000/grades');
    });

    Route::get('/preview/mail/attendance', function () {
        $attendance = Attendance::with(['student.parents'])->first();
        if (! $attendance) {
            return 'No attendance found';
        }
        $parent = $attendance->student->parents->first() ?? $attendance->student;

        return new AttendanceAlertMail($parent, $attendance, 'http://localhost:3000/attendance/justify/'.$attendance->id);
    });
}

Route::get('/', function () {
    return view('welcome');
});

Route::resource('local-admins', \App\Http\Controllers\LocalAdminController::class);
