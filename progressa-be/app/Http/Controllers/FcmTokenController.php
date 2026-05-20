<?php

namespace App\Http\Controllers;

use App\Models\FcmToken;
use Illuminate\Http\Request;

class FcmTokenController extends Controller
{
    /**
     * Store or update the FCM token for the authenticated user.
     */
    public function store(Request $request)
    {
        $request->validate([
            'token' => 'required|string',
            'device_name' => 'nullable|string|max:255',
        ]);

        // Upsert: if token exists for any user, update it; otherwise create
        FcmToken::updateOrCreate(
            ['token' => $request->token],
            [
                'user_id' => $request->user()->id,
                'device_name' => $request->device_name,
            ]
        );

        return response()->json(['message' => 'FCM token registered successfully']);
    }

    /**
     * Remove the FCM token (e.g., on logout).
     */
    public function destroy(Request $request)
    {
        $request->validate([
            'token' => 'required|string',
        ]);

        FcmToken::where('token', $request->token)
            ->where('user_id', $request->user()->id)
            ->delete();

        return response()->json(['message' => 'FCM token removed']);
    }
}
