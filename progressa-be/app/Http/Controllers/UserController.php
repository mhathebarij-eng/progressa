<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Models\Role;
use App\Models\User;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Str;

class UserController extends Controller
{
    /**
     * Split a single display name into first/last for the users table.
     *
     * @return array{first_name: string, last_name: string}
     */
    private function splitDisplayName(string $name): array
    {
        $trimmed = trim($name);
        $parts = preg_split('/\s+/', $trimmed, 2);

        return [
            'first_name' => $parts[0] ?? '',
            'last_name' => $parts[1] ?? '',
        ];
    }

    /**
     * Unique registration number: REG-{user_id}-{random_suffix}
     *
     * @return array{registration_number: string, birth_date: string}
     */
    private function baseStudentProfileData(User $user, ?string $birthDate = null): array
    {
        return [
            'registration_number' => sprintf('REG-%08d-%s', $user->id, Str::upper(Str::random(4))),
            'birth_date' => $birthDate ?? '2000-01-01',
        ];
    }

    public function index(Request $request)
    {
        $user = $request->user();
        $query = User::with(['role', 'classes', 'taughtClasses', 'parents', 'children', 'parentProfile', 'studentProfile']);

        if ($user->role->slug !== 'admin') {
            // For students/parents, only show teachers and admins
            if (in_array($user->role->slug, ['student', 'parent'])) {
                $query->whereHas('role', function ($q) {
                    $q->whereIn('slug', ['teacher', 'admin']);
                });
            }
            // For teachers, show students and admins
            elseif ($user->role->slug === 'teacher') {
                $query->whereHas('role', function ($q) {
                    $q->whereIn('slug', ['student', 'admin']);
                });
            }
        }

        if ($request->has('role')) {
            $query->whereHas('role', function ($q) use ($request) {
                $q->where('slug', $request->role);
            });
        }

        return response()->json($query->limit(50)->get());
    }

    public function store(Request $request)
    {
        $request->validate([
            'name' => 'required|string|max:255',
            'email' => 'required|string|email|max:255|unique:users',
            'password' => 'required|string|min:8',
            'role' => 'required|exists:roles,slug',
            'father_name' => 'nullable|string|max:255',
            'mother_name' => 'nullable|string|max:255',
            'father_cin' => 'nullable|string|max:255',
            'mother_cin' => 'nullable|string|max:255',
            'parents' => 'nullable|array',
            'parents.*' => 'exists:users,id',
            'children' => 'nullable|array',
            'children.*' => 'exists:users,id',
            'custom_id' => 'nullable|digits:12',
            'birth_date' => 'nullable|date|before_or_equal:today',
        ]);

        $role = Role::where('slug', $request->role)->first();

        $nameParts = $this->splitDisplayName($request->name);

        $user = User::create([
            'first_name' => $nameParts['first_name'],
            'last_name' => $nameParts['last_name'],
            'email' => $request->email,
            'password' => Hash::make($request->password),
            'role_id' => $role->id,
        ]);

        if ($request->filled('father_name') || $request->filled('mother_name')
            || $request->filled('father_cin') || $request->filled('mother_cin')) {
            $user->parentProfile()->create([
                'father_name' => $request->father_name,
                'mother_name' => $request->mother_name,
                'father_cin' => $request->father_cin,
                'mother_cin' => $request->mother_cin,
            ]);
        }

        if ($request->filled('custom_id')) {
            $user->studentProfile()->create(array_merge(
                $this->baseStudentProfileData($user, $request->input('birth_date')),
                ['custom_id' => $request->custom_id]
            ));
        }

        if ($request->has('parents')) {
            $user->parents()->sync($request->parents);
        }
        if ($request->has('children')) {
            $user->children()->sync($request->children);
        }

        return response()->json($user->load(['role', 'classes', 'parents', 'children', 'parentProfile', 'studentProfile']), 201);
    }

    public function update(Request $request, User $user)
    {
        $request->validate([
            'name' => 'sometimes|required|string|max:255',
            'email' => 'sometimes|required|string|email|max:255|unique:users,email,'.$user->id,
            'role' => 'sometimes|required|exists:roles,slug',
            'father_name' => 'nullable|string|max:255',
            'mother_name' => 'nullable|string|max:255',
            'father_cin' => 'nullable|string|max:255',
            'mother_cin' => 'nullable|string|max:255',
            'parents' => 'nullable|array',
            'parents.*' => 'exists:users,id',
            'children' => 'nullable|array',
            'children.*' => 'exists:users,id',
            'custom_id' => 'nullable|digits:12',
            'birth_date' => 'nullable|date|before_or_equal:today',
        ]);

        if ($request->has('role')) {
            $role = Role::where('slug', $request->role)->first();
            $user->role_id = $role->id;
        }

        $payload = $request->only(['email']);
        if ($request->filled('name')) {
            $nameParts = $this->splitDisplayName($request->name);
            $payload['first_name'] = $nameParts['first_name'];
            $payload['last_name'] = $nameParts['last_name'];
        }
        $user->update($payload);

        if ($request->has('father_name') || $request->has('mother_name')
            || $request->has('father_cin') || $request->has('mother_cin')) {
            $user->parentProfile()->updateOrCreate(
                ['user_id' => $user->id],
                [
                    'father_name' => $request->father_name,
                    'mother_name' => $request->mother_name,
                    'father_cin' => $request->father_cin,
                    'mother_cin' => $request->mother_cin,
                ]
            );
        }

        if ($request->filled('custom_id')) {
            $existing = $user->studentProfile;
            $base = $existing
                ? [
                    'registration_number' => $existing->registration_number,
                    'birth_date' => $existing->birth_date instanceof \DateTimeInterface
                        ? $existing->birth_date->format('Y-m-d')
                        : (string) $existing->birth_date,
                ]
                : $this->baseStudentProfileData($user, $request->input('birth_date'));

            $payload = array_merge($base, ['custom_id' => $request->custom_id]);
            if ($request->filled('birth_date')) {
                $payload['birth_date'] = $request->birth_date;
            }

            $user->studentProfile()->updateOrCreate(
                ['user_id' => $user->id],
                $payload
            );
        }

        if ($request->has('parents')) {
            $user->parents()->sync($request->parents);
        }
        if ($request->has('children')) {
            $user->children()->sync($request->children);
        }

        return response()->json($user->load(['role', 'classes', 'parents', 'children', 'parentProfile', 'studentProfile']));
    }

    public function destroy(User $user)
    {
        $user->delete();

        return response()->json(null, 204);
    }

    public function updatePreferences(Request $request)
    {
        $request->validate([
            'notifications' => 'required|array',
            'notifications.push' => 'boolean',
            'notifications.email' => 'boolean',
            'notifications.quiet_hours' => 'boolean',
        ]);

        $user = $request->user();
        $preferences = $user->preferences ?? [];
        $preferences['notifications'] = $request->input('notifications');

        $user->preferences = $preferences;
        $user->save();

        return response()->json(['message' => 'Préférences mises à jour', 'preferences' => $user->preferences]);
    }
}

