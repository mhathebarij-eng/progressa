<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Models\AcademicTerm;
use App\Models\AcademicYear;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;

class AcademicPeriodController extends Controller
{
    /** --- Academic Year Management --- */
    public function listYears()
    {
        return response()->json(AcademicYear::with('terms')->get());
    }

    public function storeYear(Request $request)
    {
        $validated = $request->validate([
            'year' => 'required|string|max:255',
            'is_current' => 'boolean',
        ]);

        return DB::transaction(function () use ($validated) {
            if ($validated['is_current'] ?? false) {
                AcademicYear::where('is_current', true)->update(['is_current' => false]);
            }

            return response()->json(AcademicYear::create($validated), 201);
        });
    }

    public function updateYear(Request $request, AcademicYear $year)
    {
        $validated = $request->validate([
            'year' => 'sometimes|required|string|max:255',
            'is_current' => 'sometimes|boolean',
        ]);

        return DB::transaction(function () use ($validated, $year) {
            if ($validated['is_current'] ?? false) {
                AcademicYear::where('is_current', true)->update(['is_current' => false]);
            }
            $year->update($validated);

            return response()->json($year);
        });
    }

    /** --- Academic Term Management --- */
    public function listTerms()
    {
        return response()->json(AcademicTerm::with('academicYear')->get());
    }

    public function storeTerm(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'academic_year_id' => 'required|exists:academic_years,id',
            'start_date' => 'required|date',
            'end_date' => 'required|date|after:start_date',
            'is_current' => 'boolean',
        ]);

        return DB::transaction(function () use ($validated) {
            if ($validated['is_current'] ?? false) {
                AcademicTerm::where('is_current', true)->update(['is_current' => false]);
            }

            return response()->json(AcademicTerm::create($validated), 201);
        });
    }

    public function updateTerm(Request $request, AcademicTerm $term)
    {
        $validated = $request->validate([
            'name' => 'sometimes|required|string|max:255',
            'start_date' => 'sometimes|required|date',
            'end_date' => 'sometimes|required|date|after:start_date',
            'is_current' => 'sometimes|boolean',
        ]);

        return DB::transaction(function () use ($validated, $term) {
            if ($validated['is_current'] ?? false) {
                AcademicTerm::where('is_current', true)->update(['is_current' => false]);
            }
            $term->update($validated);

            return response()->json($term);
        });
    }

    /** --- Global Helpers --- */
    public function getActivePeriod()
    {
        $year = AcademicYear::where('is_current', true)->first();
        $term = AcademicTerm::where('is_current', true)->first();

        return response()->json([
            'year' => $year,
            'term' => $term,
        ]);
    }
}
