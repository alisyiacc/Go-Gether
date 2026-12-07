<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\AppNotification;
use App\Models\PopupEvent;
use Illuminate\Http\Request;

class HomeInfoController extends Controller
{
    // Daftar Agenda Pop-Up (Publik)
    public function events()
    {
        $events = PopupEvent::with('country:id,name,code')->get();

        return response()->json([
            'events' => $events,
        ]);
    }

    // Daftar Notifikasi User (Wajib Login)
    public function notifications(Request $request)
    {
        $notifications = AppNotification::where('user_id', $request->user()->id)
            ->latest()
            ->get();

        return response()->json([
            'notifications' => $notifications,
        ]);
    }

    // Tandai Semua Notifikasi Sudah Dibaca
    public function markAllRead(Request $request)
    {
        AppNotification::where('user_id', $request->user()->id)
            ->where('is_read', false)
            ->update(['is_read' => true]);

        return response()->json([
            'message' => 'Semua notifikasi ditandai sudah dibaca.',
        ]);
    }
}