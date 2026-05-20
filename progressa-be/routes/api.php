<?php

use App\Http\Controllers\UserController;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\AnnouncementController;
use App\Http\Controllers\MessageController;
use App\Http\Controllers\NotificationController;
use App\Http\Controllers\FcmTokenController;
use App\Http\Controllers\AcademicPeriodController;
use App\Http\Controllers\AttendanceController;
use App\Http\Controllers\ClassController;
use App\Http\Controllers\EnrollmentController;
use App\Http\Controllers\ExamController;
use App\Http\Controllers\GradeController;
use App\Http\Controllers\SubjectController;
use App\Http\Controllers\TimetableController;
use Illuminate\Support\Facades\Route;

Route::post('/register', [AuthController::class, 'register']);
Route::post('/login', [AuthController::class, 'login']);
Route::post('/password/forgot', [AuthController::class, 'forgotPassword']);
Route::post('/password/reset', [AuthController::class, 'resetPassword'])->name('password.reset');
Route::post('/auth/2fa/verify', [AuthController::class, 'verify2fa']);

Route::middleware('auth:sanctum')->group(function () {
    // QR Login
    Route::post('/qr-login/generate', [AuthController::class, 'generateQrToken']);
    Route::post('/qr-login/verify', [AuthController::class, 'verifyQrToken'])->withoutMiddleware('auth:sanctum');

    Route::post('/logout', [AuthController::class, 'logout']);
    Route::get('/me', [AuthController::class, 'me']);

    // FCM Token Management
    Route::post('/fcm-token', [FcmTokenController::class, 'store']);
    Route::delete('/fcm-token', [FcmTokenController::class, 'destroy']);

    // 2FA Management
    Route::post('/auth/2fa/enable', [AuthController::class, 'enable2fa']);
    Route::post('/auth/2fa/confirm', [AuthController::class, 'confirm2fa']);
    Route::post('/auth/2fa/disable', [AuthController::class, 'disable2fa']);

    Route::post('/user/preferences', [UserController::class, 'updatePreferences']);

    // Unified School Data Access
    Route::middleware('role:admin,teacher,student,parent')->group(function () {
        Route::get('classes', [ClassController::class, 'index']);
        Route::get('classes/{class}', [ClassController::class, 'show']);
        Route::get('subjects', [SubjectController::class, 'index']);
        Route::get('subjects/{subject}', [SubjectController::class, 'show']);
        Route::get('grades', [GradeController::class, 'index']);
        Route::get('grades/{grade}', [GradeController::class, 'show']);
        Route::get('attendance', [AttendanceController::class, 'index']);
        Route::get('attendance/{attendance}', [AttendanceController::class, 'show']);
        Route::get('timetables', [TimetableController::class, 'index']);
        Route::get('timetables/current-session', [TimetableController::class, 'currentSession']);
        Route::get('timetables/{timetable}', [TimetableController::class, 'show']);
        Route::get('exams', [ExamController::class, 'index']);
        Route::get('contacts', [UserController::class, 'index']);
        Route::get('academic-years', [AcademicPeriodController::class, 'listYears']);
        Route::get('academic-terms', [AcademicPeriodController::class, 'listTerms']);
        Route::get('academic-periods/active', [AcademicPeriodController::class, 'getActivePeriod']);
    });

    // Admin-only Management

    Route::middleware('role:admin')->group(function () {
        Route::apiResource('users', UserController::class);

        Route::post('academic-years', [AcademicPeriodController::class, 'storeYear']);
        Route::put('academic-years/{year}', [AcademicPeriodController::class, 'updateYear']);
        Route::post('academic-terms', [AcademicPeriodController::class, 'storeTerm']);
        Route::put('academic-terms/{term}', [AcademicPeriodController::class, 'updateTerm']);

        Route::apiResource('classes', ClassController::class, ['except' => ['index', 'show']]);
        Route::apiResource('subjects', SubjectController::class, ['except' => ['index', 'show']]);
        Route::apiResource('timetables', TimetableController::class, ['except' => ['index', 'show']]);
        Route::apiResource('exams', ExamController::class, ['except' => ['index', 'show']]);
        Route::post('enrollments', [EnrollmentController::class, 'store']);
        Route::delete('enrollments', [EnrollmentController::class, 'destroy']);
    });

    // Teacher & Admin Management
    Route::middleware('role:admin,teacher')->group(function () {
        Route::post('grades/bulk', [GradeController::class, 'bulkStore']);
        Route::apiResource('grades', GradeController::class, ['except' => ['index', 'show']]);
        Route::post('attendance/bulk', [AttendanceController::class, 'bulkStore']);
        Route::apiResource('attendance', AttendanceController::class, ['except' => ['index', 'show']]);
        Route::apiResource('announcements', AnnouncementController::class, [
            'only' => ['store', 'update', 'destroy'],
        ]);
    });

    // Communication
    Route::get('/announcements', [AnnouncementController::class, 'index']);
    Route::get('/announcements/{announcement}', [AnnouncementController::class, 'show']);

    Route::get('/conversations', [MessageController::class, 'index']);
    Route::post('/messages', [MessageController::class, 'store']);
    Route::get('/conversations/{conversation}', [MessageController::class, 'show']);
    Route::apiResource('notifications', NotificationController::class);
    Route::patch('notifications/{notification}/read', [NotificationController::class, 'markAsRead']);
});
