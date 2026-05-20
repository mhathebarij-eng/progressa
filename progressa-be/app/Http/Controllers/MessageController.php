<?php

namespace App\Http\Controllers;

use App\Http\Controllers\Controller;
use App\Models\Conversation;
use App\Models\Message;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Cache;

class MessageController extends Controller
{
    public function index(Request $request)
    {
        $userId = $request->user()->id;
        $cacheKey = "conversations_user_{$userId}";

        return Cache::remember($cacheKey, now()->addMinutes(5), function () use ($userId) {
            return Conversation::with(['userOne', 'userTwo', 'messages' => function ($query) {
                $query->latest()->limit(1);
            }])
                ->where('user_one_id', $userId)
                ->orWhere('user_two_id', $userId)
                ->get();
        });
    }

    public function store(Request $request)
    {
        $request->validate([
            'recipient_id' => 'required|exists:users,id',
            'body' => 'required|string',
        ]);

        $userId = $request->user()->id;
        $recipientId = $request->recipient_id;

        // Ensure user_one_id is always the smaller ID for uniqueness
        $userOneId = min($userId, $recipientId);
        $userTwoId = max($userId, $recipientId);

        $conversation = Conversation::firstOrCreate([
            'user_one_id' => $userOneId,
            'user_two_id' => $userTwoId,
        ]);

        $message = Message::create([
            'conversation_id' => $conversation->id,
            'sender_id' => $userId,
            'body' => $request->body,
        ]);

        // Invalidate caches for both participants
        Cache::forget("conversations_user_{$userOneId}");
        Cache::forget("conversations_user_{$userTwoId}");
        Cache::forget("conversation_show_{$conversation->id}");

        return response()->json($message, 201);
    }

    public function show(Conversation $conversation, Request $request)
    {
        $userId = $request->user()->id;
        if ($conversation->user_one_id !== $userId && $conversation->user_two_id !== $userId) {
            return response()->json(['message' => 'Non autorisé'], 403);
        }

        $cacheKey = "conversation_show_{$conversation->id}";

        return Cache::remember($cacheKey, now()->addMinutes(5), function () use ($conversation) {
            return $conversation->load('messages.sender');
        });
    }
}
