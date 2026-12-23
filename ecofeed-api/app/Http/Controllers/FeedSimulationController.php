<?php

namespace App\Http\Controllers;

use App\Models\FeedSimulation;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class FeedSimulationController extends Controller
{
    public function index()
    {
        $simulations = FeedSimulation::where('user_id', auth()->id())->get();

        return response()->json([
            'success' => true,
            'data' => $simulations,
            'message' => 'Data simulasi pakan berhasil diambil',
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'pond_id' => ['required', 'integer', Rule::exists('ponds', 'id')->where('user_id', $request->user()->id)],
            'pond_name' => 'required|string|max:255',
            'formula_id' => 'required|integer',
            'formula_name' => 'required|string|max:255',
            'daily_feed_kg' => 'required|numeric|min:0',
            'factory_feed_price' => 'required|numeric|min:0',
            'alternative_feed_price' => 'required|numeric|min:0',
            'daily_saving' => 'required|numeric|min:0',
            'monthly_saving' => 'required|numeric|min:0',
        ]);

        $validated['user_id'] = auth()->id();

        $simulation = FeedSimulation::create($validated);

        return response()->json([
            'success' => true,
            'data' => $simulation,
            'message' => 'Simulasi pakan berhasil ditambahkan',
        ], 201);
    }
}
