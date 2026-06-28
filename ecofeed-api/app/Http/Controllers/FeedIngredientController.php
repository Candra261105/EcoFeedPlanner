<?php

namespace App\Http\Controllers;

use App\Models\FeedIngredient;
use Illuminate\Http\Request;

class FeedIngredientController extends Controller
{
    public function index()
    {
        $ingredients = FeedIngredient::where('user_id', auth()->id())->get();

        return response()->json([
            'success' => true,
            'data' => $ingredients,
            'message' => 'Data bahan pakan berhasil diambil',
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'name' => 'required|string|max:255',
            'category' => 'required|string|max:255',
            'price_per_kg' => 'required|numeric|min:0',
            'source_type' => 'sometimes|string|max:255',
            'source_name' => 'nullable|string|max:255',
            'availability' => 'sometimes|string|max:255',
            'nutrition_note' => 'nullable|string',
        ]);

        $validated['user_id'] = auth()->id();

        $ingredient = FeedIngredient::create($validated);

        return response()->json([
            'success' => true,
            'data' => $ingredient,
            'message' => 'Bahan pakan berhasil ditambahkan',
        ], 201);
    }

    public function show(FeedIngredient $feedIngredient)
    {
        if ($feedIngredient->user_id !== auth()->id()) {
            return response()->json([
                'success' => false,
                'message' => 'Data tidak ditemukan',
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $feedIngredient,
            'message' => 'Data bahan pakan berhasil diambil',
        ]);
    }

    public function update(Request $request, FeedIngredient $feedIngredient)
    {
        if ($feedIngredient->user_id !== auth()->id()) {
            return response()->json([
                'success' => false,
                'message' => 'Data tidak ditemukan',
            ], 404);
        }

        $validated = $request->validate([
            'name' => 'sometimes|string|max:255',
            'category' => 'sometimes|string|max:255',
            'price_per_kg' => 'sometimes|numeric|min:0',
            'source_type' => 'sometimes|string|max:255',
            'source_name' => 'nullable|string|max:255',
            'availability' => 'sometimes|string|max:255',
            'nutrition_note' => 'nullable|string',
        ]);

        $feedIngredient->update($validated);

        return response()->json([
            'success' => true,
            'data' => $feedIngredient,
            'message' => 'Bahan pakan berhasil diperbarui',
        ]);
    }

    public function destroy(FeedIngredient $feedIngredient)
    {
        if ($feedIngredient->user_id !== auth()->id()) {
            return response()->json([
                'success' => false,
                'message' => 'Data tidak ditemukan',
            ], 404);
        }

        $feedIngredient->delete();

        return response()->json([
            'success' => true,
            'data' => null,
            'message' => 'Bahan pakan berhasil dihapus',
        ]);
    }
}
