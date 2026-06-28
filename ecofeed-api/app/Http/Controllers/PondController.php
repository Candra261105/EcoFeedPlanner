<?php

namespace App\Http\Controllers;

use App\Models\Pond;
use Illuminate\Http\Request;

class PondController extends Controller
{
    public function index()
    {
        $ponds = Pond::where('user_id', auth()->id())->get();

        return response()->json([
            'success' => true,
            'data' => $ponds,
            'message' => 'Data tambak berhasil diambil',
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'pond_name' => 'required|string|max:255',
            'fish_type' => 'required|string|max:255',
            'fish_count' => 'required|integer|min:1',
            'fish_age' => 'required|integer|min:0',
            'average_weight' => 'required|numeric|min:0',
            'target_harvest_day' => 'required|integer|min:1',
            'estimated_price_per_kg' => 'required|numeric|min:0',
        ]);

        $validated['user_id'] = auth()->id();

        $pond = Pond::create($validated);

        return response()->json([
            'success' => true,
            'data' => $pond,
            'message' => 'Tambak berhasil ditambahkan',
        ], 201);
    }

    public function show(Pond $pond)
    {
        if ($pond->user_id !== auth()->id()) {
            return response()->json([
                'success' => false,
                'message' => 'Data tidak ditemukan',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $pond,
            'message' => 'Data tambak berhasil diambil',
        ]);
    }

    public function update(Request $request, Pond $pond)
    {
        if ($pond->user_id !== auth()->id()) {
            return response()->json([
                'success' => false,
                'message' => 'Data tidak ditemukan',
            ], 404);
        }

        $validated = $request->validate([
            'pond_name' => 'sometimes|string|max:255',
            'fish_type' => 'sometimes|string|max:255',
            'fish_count' => 'sometimes|integer|min:1',
            'fish_age' => 'sometimes|integer|min:0',
            'average_weight' => 'sometimes|numeric|min:0',
            'target_harvest_day' => 'sometimes|integer|min:1',
            'estimated_price_per_kg' => 'sometimes|numeric|min:0',
        ]);

        $pond->update($validated);

        return response()->json([
            'success' => true,
            'data' => $pond,
            'message' => 'Tambak berhasil diperbarui',
        ]);
    }

    public function destroy(Pond $pond)
    {
        if ($pond->user_id !== auth()->id()) {
            return response()->json([
                'success' => false,
                'message' => 'Data tidak ditemukan',
            ], 404);
        }

        $pond->delete();

        return response()->json([
            'success' => true,
            'data' => null,
            'message' => 'Tambak berhasil dihapus',
        ]);
    }
}
