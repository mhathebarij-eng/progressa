<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Models\Subject;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;
use Illuminate\Support\Str;

class SubjectController extends Controller
{
    public function index()
    {
        $user = auth()->user();
        $cacheKey = $user->hasRole('teacher')
            ? "subjects_index_teacher_{$user->id}"
            : "subjects_index";

        return Cache::remember($cacheKey, now()->addHour(), function () use ($user) {
            if ($user->hasRole('teacher')) {
                return $user->taughtSubjects()->get();
            }
            return Subject::all();
        });
    }

    public function store(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:255',
            'code' => 'nullable|string|max:50',
        ]);

        $subject = Subject::create([
            'name' => $request->name,
            'slug' => Str::slug($request->name),
            'code' => $request->code,
        ]);

        Cache::forget("subjects_index");

        return response()->json($subject, 201);
    }

    public function show(Subject $subject)
    {
        return response()->json($subject);
    }

    public function update(Request $request, Subject $subject)
    {
        $request->validate([
            'name' => 'sometimes|required|string|max:255',
            'code' => 'nullable|string|max:50',
        ]);

        if ($request->has('name')) {
            $subject->name = $request->name;
            $subject->slug = Str::slug($request->name);
        }

        if ($request->has('code')) {
            $subject->code = $request->code;
        }

        $subject->save();

        Cache::forget("subjects_index");

        return response()->json($subject);
    }

    public function destroy(Subject $subject)
    {
        $subject->delete();
        Cache::forget("subjects_index");

        return response()->json(null, 204);
    }
}
