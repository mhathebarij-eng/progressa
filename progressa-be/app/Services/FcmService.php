<?php

namespace App\Services;

use App\Models\FcmToken;
use App\Models\User;
use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;
use Exception;

class FcmService
{
    private string $projectId = 'progressa-tress';

    /**
     * Send a push notification to a single user (all their devices).
     */
    public function sendToUser(User $user, string $title, string $body, array $data = []): void
    {
        $tokens = $user->fcmTokens()->pluck('token')->toArray();
        $this->sendToTokens($tokens, $title, $body, $data);
    }

    /**
     * Send a push notification to multiple users.
     */
    public function sendToUsers($users, string $title, string $body, array $data = []): void
    {
        $tokens = FcmToken::whereIn('user_id', $users->pluck('id'))->pluck('token')->toArray();
        $this->sendToTokens($tokens, $title, $body, $data);
    }

    /**
     * Send a push notification to all users with a specific role.
     */
    public function sendToRole(string $roleSlug, string $title, string $body, array $data = []): void
    {
        $tokens = FcmToken::whereHas('user', function ($query) use ($roleSlug) {
            $query->whereHas('role', fn($q) => $q->where('slug', $roleSlug));
        })->pluck('token')->toArray();

        $this->sendToTokens($tokens, $title, $body, $data);
    }

    /**
     * Send to all registered devices.
     */
    public function sendToAll(string $title, string $body, array $data = []): void
    {
        $tokens = FcmToken::pluck('token')->toArray();
        $this->sendToTokens($tokens, $title, $body, $data);
    }

    /**
     * Send push notifications to an array of FCM tokens.
     */
    private function sendToTokens(array $tokens, string $title, string $body, array $data = []): void
    {
        if (empty($tokens)) {
            return;
        }

        $accessToken = $this->getAccessToken();
        if (!$accessToken) {
            Log::error('FCM: Could not obtain access token');
            return;
        }

        $url = "https://fcm.googleapis.com/v1/projects/{$this->projectId}/messages:send";

        foreach ($tokens as $token) {
            try {
                $response = Http::withToken($accessToken)
                    ->post($url, [
                        'message' => [
                            'token' => $token,
                            'notification' => [
                                'title' => $title,
                                'body' => $body,
                            ],
                            'data' => array_map('strval', $data),
                            'android' => [
                                'notification' => [
                                    'channel_id' => 'high_importance_channel',
                                ],
                            ],
                        ],
                    ]);

                if ($response->failed()) {
                    $error = $response->json('error.details.0.errorCode', 'UNKNOWN');
                    
                    // Remove unregistered tokens
                    if ($error === 'UNREGISTERED') {
                        FcmToken::where('token', $token)->delete();
                        Log::info("FCM: Removed unregistered token");
                    } else {
                        Log::warning("FCM: Failed to send to token", [
                            'error' => $response->json(),
                        ]);
                    }
                }
            } catch (Exception $e) {
                Log::error("FCM: Exception sending notification", [
                    'message' => $e->getMessage(),
                ]);
            }
        }
    }

    /**
     * Get a Google OAuth2 access token using the Firebase CLI's stored credentials.
     * Falls back to service account if available.
     */
    private function getAccessToken(): ?string
    {
        // Option 1: Use environment variable
        if ($token = config('services.fcm.access_token')) {
            return $token;
        }

        // Option 2: Use service account JSON file
        $serviceAccountPath = config('services.fcm.service_account_path');
        if ($serviceAccountPath && file_exists($serviceAccountPath)) {
            return $this->getTokenFromServiceAccount($serviceAccountPath);
        }

        // Option 3: Try Firebase CLI stored credentials (development only)
        $firebaseConfig = $this->getFirebaseCliConfig();
        if ($firebaseConfig) {
            return $firebaseConfig;
        }

        return null;
    }

    /**
     * Read the Firebase CLI's stored access token (development only).
     */
    private function getFirebaseCliConfig(): ?string
    {
        $paths = [
            getenv('APPDATA') . '/../.config/configstore/firebase-tools.json',
            getenv('HOME') . '/.config/configstore/firebase-tools.json',
            getenv('USERPROFILE') . '/.config/configstore/firebase-tools.json',
        ];

        foreach ($paths as $path) {
            if (file_exists($path)) {
                $config = json_decode(file_get_contents($path), true);
                $expiresAt = $config['tokens']['expires_at'] ?? 0;

                if ($expiresAt > (time() * 1000)) {
                    return $config['tokens']['access_token'] ?? null;
                }
            }
        }

        return null;
    }

    /**
     * Get access token from a Google service account JSON file.
     */
    private function getTokenFromServiceAccount(string $path): ?string
    {
        try {
            $sa = json_decode(file_get_contents($path), true);

            $header = base64_encode(json_encode(['alg' => 'RS256', 'typ' => 'JWT']));
            $now = time();
            $claims = base64_encode(json_encode([
                'iss' => $sa['client_email'],
                'scope' => 'https://www.googleapis.com/auth/firebase.messaging',
                'aud' => 'https://oauth2.googleapis.com/token',
                'iat' => $now,
                'exp' => $now + 3600,
            ]));

            $signature = '';
            openssl_sign("$header.$claims", $signature, $sa['private_key'], OPENSSL_ALGO_SHA256);
            $jwt = "$header.$claims." . base64_encode($signature);

            $response = Http::asForm()->post('https://oauth2.googleapis.com/token', [
                'grant_type' => 'urn:ietf:params:oauth:grant-type:jwt-bearer',
                'assertion' => $jwt,
            ]);

            return $response->json('access_token');
        } catch (Exception $e) {
            Log::error('FCM: Service account auth failed', ['message' => $e->getMessage()]);
            return null;
        }
    }
}
