<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Models\Enrollment;
use Illuminate\Http\Request;

class EnrollmentController extends Controller
{
    public function store(Request $request)
    {
        $request->validate([
            'student_id' => 'required|exists:users,id',
            'school_class_id' => 'required|exists:school_classes,id',
        ]);

        $enrollment = Enrollment::updateOrCreate(
            [
                'student_id' => $request->student_id,
                'academic_year_id' => $request->academic_year_id,
            ],
            [
                'school_class_id' => $request->school_class_id,
            ]
        );

        return response()->json($enrollment, 201);
    }

    public function destroy(Request $request)
    {
        $request->validate([
            'student_id' => 'required|exists:users,id',
            'school_class_id' => 'required|exists:school_classes,id',
        ]);

        Enrollment::where('student_id', $request->student_id)
            ->where('school_class_id', $request->school_class_id)
            ->delete();

        return response()->json(null, 204);
    }
}
