<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Models\Timetable;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class TimetableController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();
        $query = Timetable::with(['subject', 'teacher', 'schoolClass']);

        if ($user->hasRole('student')) {
            $class = $user->classes()->first();
            if ($class) {
                $query->where('school_class_id', $class->id);
            } else {
                return response()->json([]);
            }
        } elseif ($user->hasRole('parent')) {
            if ($request->has('student_id')) {
                // Find class directly through enrollment to avoid model overhead
                $classId = DB::table('enrollments')
                    ->where('student_id', $request->student_id)
                    ->value('school_class_id');

                if ($classId) {
                    $query->where('school_class_id', $classId);
                } else {
                    return response()->json([]);
                }
            } elseif ($request->has('school_class_id')) {
                $query->where('school_class_id', $request->school_class_id);
            } else {
                return response()->json([]);
            }
        } elseif ($user->hasRole('teacher')) {
            $query->where('user_id', $user->id);
        } else {
            if ($request->has('school_class_id')) {
                $query->where('school_class_id', $request->school_class_id);
            }
        }

        return response()->json($query->get());
    }

    public function currentSession(Request $request)
    {
        $user = $request->user();
        if (!$user->hasRole('teacher')) {
            return response()->json(['message' => 'Not authorized'], 403);
        }

        $now = now();
        $dayOfWeek = strtolower($now->format('l'));
        $currentTime = $now->format('H:i');

        // Logic to account for timezone if needed, but assuming server time for now.
        // Or cleaner: allow client to send local time, but server time is safer for "real-time" enforcement.

        $currentSession = Timetable::with(['schoolClass', 'subject'])
            ->where('user_id', $user->id)
            ->where('day_of_week', $dayOfWeek)
            ->where('start_time', '<=', $currentTime)
            ->where('end_time', '>=', $currentTime)
            ->whereHas('academicTerm', function ($query) {
                 $query->where('is_current', true);
            })
            ->first();

        if ($currentSession) {
            return response()->json([
                'active' => true,
                'session' => $currentSession
            ]);
        }

        return response()->json([
            'active' => false,
            'message' => 'No active session found'
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'day_of_week' => 'required|in:monday,tuesday,wednesday,thursday,friday,saturday,sunday',
            'start_time' => 'required',
            'end_time' => 'required',
            'school_class_id' => 'required|exists:school_classes,id',
            'subject_id' => 'required|exists:subjects,id',
            'user_id' => 'required|exists:users,id',
            'room' => 'nullable|string',
        ]);

        $timetable = Timetable::create($validated);

        return response()->json($timetable->load(['subject', 'teacher', 'schoolClass']), 201);
    }

    /**
     * Display the specified resource.
     */
    public function show(string $id)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     */
    public function update(Request $request, string $id)
    {
        //
    }

    /**
     * Remove the specified resource from storage.
     */
    public function destroy(string $id)
    {
        //
    }
}
