<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Order;
use App\Models\Kos;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class OrderController extends Controller
{
    public function index(Request $request)
    {
        $query = Order::where('user_id', $request->user()->id);

        $orders = $query->latest()->paginate(15);

        return response()->json([
            'success' => true,
            'data' => $orders,
        ]);
    }

    public function store(Request $request)
    {
        $validated = $request->validate([
            'kos_id' => 'required|exists:kos,id',
            'schedule_date' => 'required|date|after_or_equal:today',
            'schedule_time_slot' => 'required|string',
            'petugas_pref' => 'nullable|in:Perempuan,Laki-laki,Bebas',
            'notes' => 'nullable|string',
        ]);

        $order = Order::create([
            'user_id' => $request->user()->id,
            'kos_id' => $validated['kos_id'],
            'schedule_date' => $validated['schedule_date'],
            'schedule_time_slot' => $validated['schedule_time_slot'],
            'petugas_pref' => $validated['petugas_pref'] ?? 'Bebas',
            'notes' => $validated['notes'] ?? null,
            'status' => 'menungguPembayaran',
            'total' => 0, // Will be calculated based on service + addons
        ]);

        return response()->json([
            'success' => true,
            'data' => $order,
            'message' => 'Order created successfully',
        ], 201);
    }

    public function show($id)
    {
        $order = Order::with(['service', 'addons'])->findOrFail($id);

        return response()->json([
            'success' => true,
            'data' => $order,
        ]);
    }

    public function updateStatus(Request $request, $id)
    {
        $validated = $request->validate([
            'status' => ['required', Rule::in(['menungguPembayaran', 'diproses', 'dalamPerjalanan', 'selesai', 'dibatalkan'])],
        ]);

        $order = Order::findOrFail($id);
        $order->status = $validated['status'];
        $order->save();

        return response()->json([
            'success' => true,
            'data' => $order,
        ]);
    }

    public function submitRating(Request $request, $id)
    {
        $validated = $request->validate([
            'service_rating' => 'required|integer|min:1|max:5',
            'petugas_rating' => 'required|integer|min:1|max:5',
            'review' => 'nullable|string|max:500',
        ]);

        $order = Order::findOrFail($id);
        $order->service_rating = $validated['service_rating'];
        $order->petugas_rating = $validated['petugas_rating'];
        $order->review = $validated['review'];
        $order->save();

        return response()->json([
            'success' => true,
            'data' => $order,
            'message' => 'Rating submitted successfully',
        ]);
    }
}