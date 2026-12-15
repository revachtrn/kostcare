<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Order;
use Illuminate\Http\Request;
use Illuminate\Validation\Rule;

class OrderController extends Controller
{
    private const STATUSES = [
        'menungguPembayaran',
        'diproses',
        'dalamPerjalanan',
        'selesai',
        'dibatalkan',
    ];

    /** Daftar pesanan milik user yang sedang login. */
    public function index(Request $request)
    {
        $orders = $request->user()
            ->orders()
            ->latest('id')
            ->get()
            ->map(fn (Order $order) => $this->format($order))
            ->values();

        return response()->json([
            'success' => true,
            'data' => $orders,
        ]);
    }

    /** Simpan pesanan baru (idempotent: kode yang sama tidak akan dobel). */
    public function store(Request $request)
    {
        $validated = $request->validate([
            'code' => 'required|string|max:40',
            'service' => 'required|array',
            'service.id' => 'required',
            'service.name' => 'required|string',
            'addons' => 'nullable|array',
            'schedule_date' => 'required|date',
            'schedule_time_slot' => 'required|string|max:50',
            'petugas_pref' => 'nullable|in:Perempuan,Laki-laki,Bebas',
            'address' => 'nullable|string',
            'notes' => 'nullable|string',
            'total' => 'required|integer|min:0',
            'payment_method' => 'nullable|in:qris,va',
            'va_number' => 'nullable|string|max:50',
        ]);

        $order = $request->user()->orders()->firstOrCreate(
            ['code' => $validated['code']],
            [
                'service_snapshot' => $request->input('service'),
                'addons' => $request->input('addons', []),
                'schedule_date' => $validated['schedule_date'],
                'schedule_time_slot' => $validated['schedule_time_slot'],
                'petugas_pref' => $validated['petugas_pref'] ?? 'Bebas',
                'address' => $validated['address'] ?? null,
                'notes' => $validated['notes'] ?? null,
                'total' => $validated['total'],
                'payment_method' => $validated['payment_method'] ?? 'qris',
                'va_number' => $validated['va_number'] ?? null,
                'status' => 'menungguPembayaran',
            ]
        );

        return response()->json([
            'success' => true,
            'data' => $this->format($order),
            'message' => 'Order created successfully',
        ], 201);
    }

    public function show(Request $request, string $code)
    {
        $order = $this->findOwned($request, $code);

        return response()->json([
            'success' => true,
            'data' => $this->format($order),
        ]);
    }

    public function updateStatus(Request $request, string $code)
    {
        $validated = $request->validate([
            'status' => ['required', Rule::in(self::STATUSES)],
            'payment_method' => 'nullable|in:qris,va',
        ]);

        $order = $this->findOwned($request, $code);
        $order->status = $validated['status'];

        if (! empty($validated['payment_method'])) {
            $order->payment_method = $validated['payment_method'];
        }

        $order->save();

        return response()->json([
            'success' => true,
            'data' => $this->format($order),
        ]);
    }

    public function submitRating(Request $request, string $code)
    {
        $validated = $request->validate([
            'service_rating' => 'required|integer|min:1|max:5',
            'petugas_rating' => 'required|integer|min:1|max:5',
            'review' => 'nullable|string|max:500',
        ]);

        $order = $this->findOwned($request, $code);
        $order->service_rating = $validated['service_rating'];
        $order->petugas_rating = $validated['petugas_rating'];
        $order->review = $validated['review'] ?? null;
        $order->save();

        return response()->json([
            'success' => true,
            'data' => $this->format($order),
            'message' => 'Rating submitted successfully',
        ]);
    }

    /** Hanya boleh mengakses pesanan milik sendiri. */
    private function findOwned(Request $request, string $code): Order
    {
        return $request->user()->orders()->where('code', $code)->firstOrFail();
    }

    private function format(Order $order): array
    {
        return [
            'code' => $order->code,
            'status' => $order->status,
            'payment_method' => $order->payment_method,
            'va_number' => $order->va_number,
            'service' => $order->service_snapshot,
            'addons' => $order->addons ?? [],
            'schedule_date' => $order->schedule_date?->format('Y-m-d'),
            'schedule_time_slot' => $order->schedule_time_slot,
            'petugas_pref' => $order->petugas_pref,
            'address' => $order->address,
            'notes' => $order->notes,
            'total' => $order->total,
            'service_rating' => $order->service_rating,
            'petugas_rating' => $order->petugas_rating,
            'review' => $order->review,
            'created_at' => $order->created_at?->toIso8601String(),
        ];
    }
}