<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Models\Grade;
use App\Models\Subject;
use Illuminate\Http\Request;

class GradeController extends Controller
{
    /**
     * Display a listing of the resource.
     */
    public function index(Request $request)
    {
        $user = $request->user();
        $query = Grade::with(['student', 'subject', 'teacher', 'schoolClass', 'academicTerm.academicYear']);

        // Enforce privacy for non-admin roles
        if ($user->role->slug === 'student') {
            $query->where('student_id', $user->id);
        } elseif ($user->role->slug === 'parent') {
            if ($request->has('student_id')) {
                $query->where('student_id', $request->student_id);
            } else {
                return response()->json([]);
            }
        } elseif ($user->role->slug === 'teacher') {
            // Teachers see only the grades they've recorded
            $query->where('teacher_id', $user->id);
        }

        if ($request->has('student_id')) {
            $query->where('student_id', $request->student_id);
        }

        if ($request->has('subject_id')) {
            $query->where('subject_id', $request->subject_id);
        }

        if ($request->has('term')) {
            $query->where('term', $request->term);
        }

        if ($request->has('school_class_id')) {
            $query->where('school_class_id', $request->school_class_id);
        }

        if ($request->has('exam_id')) {
            $query->where('exam_id', $request->exam_id);
        }

        return response()->json($query->orderBy('created_at', 'desc')->get());
    }

    /**
     * Store a newly created resource in storage.
     */
    public function store(Request $request)
    {
        $request->validate([
            'student_id' => 'required|exists:users,id',
            'subject_id' => 'required|exists:subjects,id',
            'score' => 'required|numeric|min:0|max:20',
            'term' => 'nullable|string',
            'comments' => 'nullable|string',
            'school_class_id' => 'nullable|exists:school_classes,id',
            'academic_term_id' => 'nullable|exists:academic_terms,id',
            'exam_id' => 'nullable|exists:exams,id',
        ]);

        $grade = Grade::create([
            'student_id' => $request->student_id,
            'subject_id' => $request->subject_id,
            'teacher_id' => $request->user()->id,
            'score' => $request->score,
            'comments' => $request->comments,
            'school_class_id' => $request->school_class_id,
            'academic_term_id' => $request->academic_term_id,
            'exam_id' => $request->exam_id,
        ]);

        return response()->json($grade, 201);
    }

    /**
     * Bulk store grades for a class/subject.
     */
    public function bulkStore(Request $request)
    {
        $request->validate([
            'subject_id' => 'required|exists:subjects,id',
            'academic_term_id' => 'required|exists:academic_terms,id',
            'exam_id' => 'nullable|exists:exams,id',
            'description' => 'nullable|string|max:255',
            'grades' => 'required|array',
            'grades.*.student_id' => 'required|exists:users,id',
            'grades.*.score' => 'required|numeric|min:0|max:20',
            'grades.*.comments' => 'nullable|string',
        ]);

        $teacherId = $request->user()->id;
        $createdGrades = [];
        $academicYear = $request->academic_year ?? '2025-2026';

        foreach ($request->grades as $gradeData) {
            $studentId = $gradeData['student_id'];
            $grade = Grade::create([
                'student_id' => $studentId,
                'subject_id' => $request->subject_id,
                'teacher_id' => $teacherId,
                'score' => $gradeData['score'],
                'comments' => $gradeData['comments'] ?? null,
                'school_class_id' => $request->school_class_id,
                'academic_term_id' => $request->academic_term_id,
                'exam_id' => $request->exam_id,
                'description' => $request->description,
            ]);
            $createdGrades[] = $grade;
        }

        return response()->json($createdGrades, 201);
    }

    public function show(Grade $grade)
    {
        return response()->json($grade->load(['student', 'subject', 'teacher']));
    }

    public function update(Request $request, Grade $grade)
    {
        $request->validate([
            'score' => 'sometimes|required|numeric|min:0|max:100',
            'comments' => 'nullable|string',
        ]);

        $grade->update($request->only(['score', 'comments']));

        return response()->json($grade);
    }

    public function destroy(Grade $grade)
    {
        $grade->delete();

        return response()->json(null, 204);
    }
}
