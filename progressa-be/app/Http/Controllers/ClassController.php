<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Models\SchoolClass;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Str;

class ClassController extends Controller
{
    public function index()
    {
        $user = auth()->user();
        $cacheKey = $user->hasRole('teacher')
            ? "school_classes_index_teacher_{$user->id}"
            : "school_classes_index";

        return Cache::remember($cacheKey, now()->addHour(), function () use ($user) {
            $query = SchoolClass::with(['academicYear'])->withCount('students');

            if ($user->hasRole('teacher')) {
                $classIds = $user->taughtClasses()->pluck('school_classes.id');
                $query->whereIn('id', $classIds);
            }

            return $query->get();
        });
    }

    public function store(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:255',
            'description' => 'nullable|string',
            'academic_year_id' => 'required|exists:academic_years,id',
        ]);

        $schoolClass = SchoolClass::create([
            'name' => $request->name,
            'slug' => Str::slug($request->name),
            'description' => $request->description,
            'academic_year_id' => $request->academic_year_id,
        ]);

        Cache::forget("school_classes_index");

        return response()->json($schoolClass, 201);
    }

    public function show($class)
    {
        $schoolClass = SchoolClass::findOrFail($class);

        return response()->json($schoolClass->load('students.studentProfile'));
    }

    public function update(Request $request, SchoolClass $schoolClass)
    {
        $request->validate([
            'name' => 'sometimes|required|string|max:255',
            'description' => 'nullable|string',
            'academic_year_id' => 'sometimes|required|exists:academic_years,id',
        ]);

        if ($request->has('name')) {
            $schoolClass->name = $request->name;
            $schoolClass->slug = Str::slug($request->name);
        }

        if ($request->has('academic_year_id')) {
            $schoolClass->academic_year_id = $request->academic_year_id;
        }

        if ($request->has('description')) {
            $schoolClass->description = $request->description;
        }

        $schoolClass->save();

        Cache::forget("school_classes_index");

        return response()->json($schoolClass);
    }

    public function destroy(SchoolClass $schoolClass)
    {
        $schoolClass->delete();
        Cache::forget("school_classes_index");

        return response()->json(null, 204);
    }
}
