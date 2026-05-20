<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Models\Attendance;
use Illuminate\Http\Request;

class AttendanceController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();
        $query = Attendance::with(['student.classes', 'schoolClass']);

        if ($user->hasRole('student')) {
            $query->where('student_id', $user->id);
        } elseif ($user->hasRole('parent')) {
            if ($request->has('student_id')) {
                $query->where('student_id', $request->student_id);
            } else {
                return response()->json([]);
            }
        } elseif ($user->hasRole('teacher')) {
            $classIds = $user->taughtClasses()->pluck('school_classes.id');
            $query->whereIn('school_class_id', $classIds);
        } else {
            if ($request->has('student_id')) {
                $query->where('student_id', $request->student_id);
            }
        }

        if ($request->has('date')) {
            $query->where('date', $request->date);
        }

        if ($request->has('school_class_id')) {
            $query->where('school_class_id', $request->school_class_id);
        }

        return response()->json($query->orderBy('date', 'desc')->get());
    }

    public function store(Request $request)
    {
        $request->validate([
            'student_id' => 'required|exists:users,id',
            'date' => 'required|date',
            'status' => 'required|in:present,absent,late,excused',
            'session' => 'nullable|string',
            'reason' => 'nullable|string',
            'justification_path' => 'nullable|string',
            'is_justified' => 'boolean',
            'school_class_id' => 'nullable|exists:school_classes,id',
        ]);

        $attendance = Attendance::create($request->all());

        return response()->json($attendance, 201);
    }

    /**
     * Bulk store absences for a class.
     */
    public function bulkStore(Request $request)
    {
        $request->validate([
            'date' => 'required|date',
            'session' => 'nullable|string',
            'school_class_id' => 'nullable|exists:school_classes,id',
            'attendances' => 'required|array',
            'attendances.*.student_id' => 'required|exists:users,id',
            'attendances.*.status' => 'required|in:present,absent,late,excused',
            'attendances.*.reason' => 'nullable|string',
            'attendances.*.is_justified' => 'boolean',
        ]);

        $createdAttendances = [];

        foreach ($request->attendances as $attendanceData) {
            $studentId = $attendanceData['student_id'];
            $attendance = Attendance::create([
                'student_id' => $studentId,
                'date' => $request->date,
                'status' => $attendanceData['status'],
                'session' => $request->session,
                'reason' => $attendanceData['reason'] ?? null,
                'is_justified' => $attendanceData['is_justified'] ?? false,
                'school_class_id' => $request->school_class_id,
            ]);
            $createdAttendances[] = $attendance;
        }

        return response()->json($createdAttendances, 201);
    }

    public function show(Attendance $attendance)
    {
        return response()->json($attendance->load('student'));
    }

    public function update(Request $request, Attendance $attendance)
    {
        $request->validate([
            'status' => 'sometimes|required|in:present,absent,late,excused',
            'reason' => 'nullable|string',
            'is_justified' => 'boolean',
            'justification_path' => 'nullable|string',
        ]);

        $attendance->update($request->only(['status', 'reason', 'is_justified', 'justification_path']));

        return response()->json($attendance);
    }

    public function destroy(Attendance $attendance)
    {
        $attendance->delete();

        return response()->json(null, 204);
    }
}
