<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Models\Exam;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class ExamController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();
        $query = Exam::with(['subject', 'schoolClass']);

        if ($user->hasRole('student')) {
            $class = $user->classes()->first();
            if ($class) {
                $query->where('school_class_id', $class->id);
            } else {
                return response()->json([]);
            }
        } elseif ($user->hasRole('parent')) {
            if ($request->has('student_id')) {
                $classId = DB::table('enrollments')
                    ->where('student_id', $request->student_id)
                    ->value('school_class_id');

                if ($classId) {
                    $query->where('school_class_id', $classId);
                } else {
                    return response()->json([]);
                }
            } else {
                return response()->json([]);
            }
        } elseif ($user->hasRole('teacher')) {
            $classIds = $user->taughtClasses()->pluck('school_classes.id');
            $query->whereIn('school_class_id', $classIds);
        } elseif ($request->has('school_class_id')) {
            $query->where('school_class_id', $request->school_class_id);
        }

        return response()->json($query->orderBy('date')->orderBy('start_time')->get());
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'title' => 'required|string',
            'description' => 'nullable|string',
            'date' => 'required|date',
            'start_time' => 'required',
            'end_time' => 'required',
            'subject_id' => 'required|exists:subjects,id',
            'school_class_id' => 'required|exists:school_classes,id',
            'term' => 'nullable|string',
            'type' => 'nullable|string',
            'room' => 'nullable|string',
        ]);

        $exam = Exam::create($validated);

        return response()->json($exam->load(['subject', 'schoolClass']), 201);
    }

    public function show(Exam $exam)
    {
        return response()->json($exam->load(['subject', 'schoolClass']));
    }

    public function update(Request $request, Exam $exam)
    {
        $validated = $request->validate([
            'title' => 'sometimes|required|string',
            'description' => 'nullable|string',
            'date' => 'sometimes|required|date',
            'start_time' => 'sometimes|required',
            'end_time' => 'sometimes|required',
            'room' => 'nullable|string',
        ]);

        $exam->update($validated);

        return response()->json($exam);
    }

    public function destroy(Exam $exam)
    {
        $exam->delete();

        return response()->json(null, 204);
    }
}
