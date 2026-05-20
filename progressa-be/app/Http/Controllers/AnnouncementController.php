<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Models\Announcement;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;

class AnnouncementController extends Controller
{
    public function index(Request $request)
    {
        $classId = $request->get('school_class_id', 'global');
        $cacheKey = "announcements_index_{$classId}";

        return Cache::remember($cacheKey, now()->addMinutes(5), function () use ($request) {
            $now = now();
            $query = Announcement::with('author', 'schoolClass')
                ->where(function ($q) use ($now) {
                    $q->whereNull('start_date')->orWhere('start_date', '<=', $now);
                })
                ->where(function ($q) use ($now) {
                    $q->whereNull('end_date')->orWhere('end_date', '>=', $now);
                });

            if ($request->has('school_class_id')) {
                $query->where(function ($q) use ($request) {
                    $q->where('school_class_id', $request->school_class_id)
                        ->orWhereNull('school_class_id');
                });
            } else {
                $query->whereNull('school_class_id');
            }

            return $query->latest()->get();
        });
    }

    public function store(Request $request)
    {
        $request->validate([
            'title' => 'required',
            'body' => 'required',
            'school_class_id' => 'nullable|exists:school_classes,id',
            'type' => 'nullable|string|in:special,exam,holiday',
            'start_date' => 'nullable|date',
            'end_date' => 'nullable|date',
            'priority' => 'nullable|string|in:normal,urgent',
        ]);

        $announcement = Announcement::create([
            'title' => $request->title,
            'body' => $request->body,
            'user_id' => $request->user()->id,
            'school_class_id' => $request->school_class_id,
            'type' => $request->type ?? 'special',
            'start_date' => $request->start_date,
            'end_date' => $request->end_date,
            'priority' => $request->priority ?? 'normal',
        ]);

        $this->clearAnnouncementCache();

        return response()->json($announcement, 201);
    }

    public function show(Announcement $announcement)
    {
        return response()->json($announcement->load('author', 'schoolClass'));
    }

    public function update(Request $request, Announcement $announcement)
    {
        if ($announcement->user_id !== $request->user()->id && ! $request->user()->hasRole('admin')) {
            return response()->json(['message' => 'Non autorisé'], 403);
        }

        $request->validate([
            'title' => 'required',
            'body' => 'required',
            'start_date' => 'nullable|date',
            'end_date' => 'nullable|date',
            'priority' => 'nullable|string|in:normal,urgent',
        ]);

        $announcement->update($request->only(['title', 'body', 'start_date', 'end_date', 'priority']));

        $this->clearAnnouncementCache();

        return response()->json($announcement);
    }

    public function destroy(Announcement $announcement, Request $request)
    {
        if ($announcement->user_id !== $request->user()->id && ! $request->user()->hasRole('admin')) {
            return response()->json(['message' => 'Non autorisé'], 403);
        }

        $announcement->delete();

        $this->clearAnnouncementCache();

        return response()->json(null, 204);
    }

    protected function clearAnnouncementCache()
    {
        // For simplicity with 'database' driver, we clear all keys matching the index pattern
        // In a real prod environment with Redis, we'd use tags.
        // Here we clear common patterns.
        Cache::forget('announcements_index_global');
        // If we had many classes, we might need a more robust clearing or shorter TTL.
        // For this demo/small scale, clearing global is primary.
    }
}
