<?php

namespace App\Http\Controllers;

use App\Models\GrowthLog;
use App\Models\Pond;
use Illuminate\Http\Request;

class GrowthLogController extends Controller
{
    public function index(Pond $pond)
    {
        if ($pond->user_id !== auth()->id()) {
            return response()->json([
                'success' => false,
                'message' => 'Data tidak ditemukan',
            ], 404);
        }

        $logs = GrowthLog::where('pond_id', $pond->id)
            ->where('user_id', auth()->id())
            ->orderBy('log_date', 'desc')
            ->get();

        return response()->json([
            'success' => true,
            'data' => $logs,
            'message' => 'Data growth log berhasil diambil',
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'pond_id' => 'required|exists:ponds,id',
            'pond_name' => 'required|string|max:255',
            'formula_id' => 'required|integer',
            'formula_name' => 'required|string|max:255',
            'log_date' => 'required|date',
            'average_weight' => 'required|numeric|min:0',
            'alive_fish_count' => 'required|integer|min:0',
            'total_feed_used' => 'required|numeric|min:0',
            'biomass' => 'required|numeric|min:0',
            'fcr' => 'nullable|numeric|min:0',
            'note' => 'nullable|string',
        ]);

        $pond = Pond::find($validated['pond_id']);

        if ($pond->user_id !== auth()->id()) {
            return response()->json([
                'success' => false,
                'message' => 'Data tidak ditemukan',
            ], 404);
        }

        $validated['user_id'] = auth()->id();

        $log = GrowthLog::create($validated);

        return response()->json([
            'success' => true,
            'data' => $log,
            'message' => 'Growth log berhasil ditambahkan',
        ], 201);
    }

    public function destroy(GrowthLog $growthLog)
    {
        if ($growthLog->user_id !== auth()->id()) {
            return response()->json([
                'success' => false,
                'message' => 'Data tidak ditemukan',
            ], 404);
        }

        $growthLog->delete();

        return response()->json([
            'success' => true,
            'data' => null,
            'message' => 'Growth log berhasil dihapus',
        ]);
    }
}
