<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Kos;
use Illuminate\Http\Request;

class KosController extends Controller
{
    public function index(Request $request)
    {
        $query = Kos::query();

        // Optional filtering
        if ($request->filled('search')) {
            $query->where('name', 'like', '%' . $request->search . '%');
        }

        $kos = $query->latest()->paginate(12);

        return response()->json([
            'success' => true,
            'data' => $kos,
        ]);
    }

    public function show($id)
    {
        $kos = Kos::with('services')->findOrFail($id);

        return response()->json([
            'success' => true,
            'data' => $kos,
        ]);
    }
}