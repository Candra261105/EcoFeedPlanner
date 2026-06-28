<?php

namespace App\Http\Controllers;

use App\Models\FeedFormula;
use Illuminate\Http\Request;

class FeedFormulaController extends Controller
{
    public function index()
    {
        $formulas = FeedFormula::where('user_id', auth()->id())->get();

        return response()->json([
            'success' => true,
            'data' => $formulas,
            'message' => 'Data formula pakan berhasil diambil',
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'formula_name' => 'required|string|max:255',
            'ingredients' => 'required|array',
            'total_cost_per_kg' => 'required|numeric|min:0',
        ]);

        $validated['user_id'] = auth()->id();

        $formula = FeedFormula::create($validated);

        return response()->json([
            'success' => true,
            'data' => $formula,
            'message' => 'Formula pakan berhasil ditambahkan',
        ], 201);
    }

    public function destroy(FeedFormula $feedFormula)
    {
        if ($feedFormula->user_id !== auth()->id()) {
            return response()->json([
                'success' => false,
                'message' => 'Data tidak ditemukan',
            ], 404);
        }

        $feedFormula->delete();

        return response()->json([
            'success' => true,
            'data' => null,
            'message' => 'Formula pakan berhasil dihapus',
        ]);
    }
}
