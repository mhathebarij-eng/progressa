<?php

namespace App\Http\Controllers;

use App\Mail\PasswordResetCodeMail;
use App\Mail\TwoFactorCodeMail;
use App\Models\Role;
use App\Models\QrLoginToken;
use App\Models\User;
use App\Models\ParentProfile;
use Carbon\Carbon;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Mail;
use Illuminate\Support\Str;
use Illuminate\Validation\ValidationException;
use Exception;

class AuthController extends Controller
{
    public function register(Request $request)
    {
        $request->validate([
            'first_name' => 'required|array',
            'last_name' => 'required|array',
            'email' => 'required|string|email|max:255|unique:users',
            'password' => 'required|string|min:8|confirmed',
            'role_slug' => 'required|string|exists:roles,slug',
        ]);

        $role = Role::where('slug', $request->role_slug)->first();

        $user = User::create([
            'first_name' => json_encode($request->first_name),
            'last_name' => json_encode($request->last_name),
            'email' => $request->email,
            'password' => Hash::make($request->password),
            'role_id' => $role->id,
        ]);

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'access_token' => $token,
            'token_type' => 'Bearer',
            'user' => $user->load('role'),
        ]);
    }

    public function login(Request $request)
    {
        $request->validate([
            'email' => 'required|email',
            'password' => 'required',
        ]);

        $user = User::where('email', $request->email)->first();

        if (! $user || ! Hash::check($request->password, $user->password)) {
            throw ValidationException::withMessages([
                'email' => ['Les identifiants fournis sont incorrects.'],
            ]);
        }

        if ($user->two_factor_confirmed_at) {
            $this->sendTwoFactorCode($user->email);

            return response()->json([
                'requires_two_factor' => true,
                'email' => $user->email,
            ]);
        }

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'access_token' => $token,
            'token_type' => 'Bearer',
            'user' => $user->load('role'),
        ]);
    }

    private function sendTwoFactorCode(string $email)
    {
        $code = rand(100000, 999999);

        DB::table('two_factor_codes')->updateOrInsert(
            ['email' => $email],
            [
                'code' => $code,
                'created_at' => now(),
            ]
        );

        Mail::to($email)->send(new TwoFactorCodeMail($code));
    }

    public function verify2fa(Request $request)
    {
        $request->validate([
            'email' => 'required|email|exists:users,email',
            'code' => 'required|string',
        ]);

        $record = DB::table('two_factor_codes')
            ->where('email', $request->email)
            ->where('code', $request->code)
            ->first();

        if (! $record || Carbon::parse($record->created_at)->addMinutes(15)->isPast()) {
            return response()->json(['message' => 'Code de vérification invalide ou expiré'], 401);
        }

        $user = User::where('email', $request->email)->first();
        DB::table('two_factor_codes')->where('email', $request->email)->delete();

        $token = $user->createToken('auth_token')->plainTextToken;

        return response()->json([
            'access_token' => $token,
            'token_type' => 'Bearer',
            'user' => $user->load('role'),
        ]);
    }

    public function enable2fa(Request $request)
    {
        $user = $request->user();

        if ($user->two_factor_confirmed_at) {
            return response()->json(['message' => 'L\'authentification à deux facteurs est déjà activée'], 400);
        }

        $user->two_factor_confirmed_at = now();
        $user->save();

        return response()->json([
            'message' => 'Authentification à deux facteurs activée avec succès',
        ]);
    }

    public function confirm2fa(Request $request)
    {
        $request->validate(['code' => 'required|string']);

        $user = $request->user();

        $record = DB::table('two_factor_codes')
            ->where('email', $user->email)
            ->where('code', $request->code)
            ->first();

        if (! $record || Carbon::parse($record->created_at)->addMinutes(15)->isPast()) {
            return response()->json(['message' => 'Code de vérification invalide ou expiré'], 400);
        }

        $user->two_factor_confirmed_at = now();
        $user->save();

        DB::table('two_factor_codes')->where('email', $user->email)->delete();

        return response()->json(['message' => 'Authentification à deux facteurs activée avec succès']);
    }

    public function disable2fa(Request $request)
    {
        $user = $request->user();
        $user->two_factor_confirmed_at = null;
        $user->save();

        return response()->json(['message' => 'Authentification à deux facteurs désactivée avec succès']);
    }

    public function generateQrToken(Request $request)
    {
        $user = $request->user();
        $targetUserId = $request->target_user_id;

        // Logic 1: Parent generating for Child
        if ($user->hasRole('parent') || $user->hasRole('admin')) {
            $isRelated = DB::table('parent_student')
                ->where('parent_id', $user->id)
                ->where('student_id', $targetUserId)
                ->exists();

            if (!$isRelated && !$user->hasRole('admin')) {
                return response()->json(['message' => 'Non autorisé : Cet enfant ne vous est pas lié.'], 403);
            }
        }
        // Logic 2: Child generating for Parent (requires Parent CIN)
        elseif ($user->hasRole('student')) {
            $request->validate(['parent_cin' => 'required|string']);
            $parentCin = $request->parent_cin;

            // Find parent profile by CIN
            $parentProfile = ParentProfile::where(function($query) use ($parentCin) {
                $query->where('father_cin', $parentCin)
                      ->orWhere('mother_cin', $parentCin);
            })->first();

            if (!$parentProfile) {
                return response()->json(['message' => 'Parent introuvable avec ce CIN.'], 404);
            }

            $parent = $parentProfile->user;
            if (!$parent) {
                return response()->json(['message' => 'Utilisateur lié au profil introuvable.'], 404);
            }

            // Relationship check: ensure the student is linked to this parent
            $isRelated = DB::table('parent_student')
                ->where('student_id', $user->id)
                ->where('parent_id', $parent->id)
                ->exists();

            if (!$isRelated) {
                return response()->json(['message' => 'Accès non autorisé : ce parent ne vous est pas lié.'], 403);
            }

            $targetUserId = $parent->id;
        } else {
            return response()->json(['message' => 'Rôle non autorisé pour cette action.'], 403);
        }

        // Generate Token
        $token = Str::random(64);
        QrLoginToken::create([
            'token' => $token,
            'user_id' => $targetUserId,
            'expires_at' => now()->addMinutes(15),
        ]);

        return response()->json([
            'token' => $token,
            'expires_at' => now()->addMinutes(15),
        ]);
    }

    public function verifyQrToken(Request $request)
    {
        $request->validate(['token' => 'required|string']);

        $qrToken = QrLoginToken::where('token', $request->token)->first();

        if (!$qrToken || $qrToken->isExpired()) {
            return response()->json(['message' => 'Code QR invalide ou expiré.'], 401);
        }

        $user = $qrToken->user;
        $token = $user->createToken('auth_token')->plainTextToken;

        // Delete the token after use
        $qrToken->delete();

        return response()->json([
            'access_token' => $token,
            'token_type' => 'Bearer',
            'user' => $user->load('role'),
        ]);
    }

    public function logout(Request $request)
    {
        $request->user()->currentAccessToken()->delete();

        return response()->json(['message' => 'Déconnexion réussie']);
    }

    public function me(Request $request)
    {
        $user = $request->user()->load('role');

        if ($user->role->slug === 'teacher') {
            $user->load(['taughtSubjects', 'taughtClasses']);
        }

        if ($user->role->slug === 'parent') {
            $user->load('children');
        }

        if ($user->role->slug === 'student') {
            $user->load('parents');
        }

        return response()->json($user);
    }

    public function forgotPassword(Request $request)
    {
        $request->validate(['email' => 'required|email|exists:users,email']);

        $code = rand(100000, 999999);

        DB::table('password_reset_codes')->updateOrInsert(
            ['email' => $request->email],
            [
                'code' => $code,
                'created_at' => now(),
            ]
        );

        Mail::to($request->email)->send(new PasswordResetCodeMail($code));

        return response()->json(['message' => 'Code de vérification envoyé par e-mail']);
    }

    public function resetPassword(Request $request)
    {
        $request->validate([
            'email' => 'required|email|exists:users,email',
            'code' => 'required|numeric|digits:6',
            'password' => 'required|min:8|confirmed',
        ]);

        $record = DB::table('password_reset_codes')
            ->where('email', $request->email)
            ->where('code', $request->code)
            ->first();

        if (! $record || Carbon::parse($record->created_at)->addMinutes(15)->isPast()) {
            return response()->json(['message' => 'Code invalide ou expiré'], 400);
        }

        $user = User::where('email', $request->email)->first();
        $user->forceFill([
            'password' => Hash::make($request->password),
        ])->setRememberToken(Str::random(60));
        $user->save();

        DB::table('password_reset_codes')->where('email', $request->email)->delete();

        return response()->json(['message' => 'Mot de passe réinitialisé avec succès']);
    }
}
