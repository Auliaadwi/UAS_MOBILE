<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Product;
use Illuminate\Http\Request;
use Illuminate\Support\Str;
use Illuminate\Support\Facades\DB;

class ProductController extends Controller
{
  public function index(Request $request)
{
    $query = Product::with('category')
        ->where('active', 1)
        ->when($request->search, function ($q) use ($request) {
            $q->where(function ($sub) use ($request) {
                $sub->where('name', 'like', "%{$request->search}%")
                    ->orWhere('sku', 'like', "%{$request->search}%");
            });
        })
        ->when(
            $request->category_id,
            fn ($q) => $q->where('category_id', $request->category_id)
        );

    return response()->json($query->paginate(20));
}

   public function store(Request $request)
{
    $validated = $request->validate([
        'name' => 'required|string|max:255',
        'sku' => 'required|string|unique:products,sku',
        'category_id' => 'nullable|exists:categories,id',
        'sell_price' => 'required|numeric|min:0',
        'cost_price' => 'nullable|numeric|min:0',
        'stock' => 'nullable|integer|min:0',
        'unit' => 'nullable|string|max:50',
        'image' => 'nullable|string',
    ]);

    $product = Product::create($validated);

    return response()->json([
        'success' => true,
        'data' => $product
    ], 201);
}


public function update(Request $request, $id)
{
    $product = Product::findOrFail($id);

    $validated = $request->validate([
        'name' => 'required|string|max:255',
        // allow updating SKU (unique except current product)
        'sku' => 'required|string|unique:products,sku,'.$id,
        'category_id' => 'nullable|exists:categories,id',
        'sell_price' => 'required|numeric|min:0',
        'cost_price' => 'nullable|numeric|min:0',
        // allow updating stock
        'stock' => 'nullable|integer|min:0',
        'unit' => 'nullable|string|max:50',
        'image' => 'nullable|string',
    ]);

    $product->update($validated);

    return response()->json([
        'success' => true,
        'data' => $product
    ]);
}

    public function import(Request $request)
    {
        $request->validate([
            'file' => 'required|file|mimes:csv,txt'
        ]);

        $file = fopen($request->file('file')->getRealPath(), 'r');

        DB::beginTransaction();

        try {
            $header = fgetcsv($file);
            $created = 0;

            while (($row = fgetcsv($file)) !== false) {
                $data = array_combine($header, $row);

                // Validasi per baris (barcode column removed)
                if (
                    empty($data['name']) ||
                    empty($data['sku']) ||
                    empty($data['sell_price'])
                ) {
                    continue;
                }

                // Skip jika SKU sudah ada
                if (Product::where('sku', $data['sku'])->exists()) {
                    continue;
                }

                Product::create([
                    'name' => $data['name'],
                    'sku' => $data['sku'],
                    'category_id' => $data['category_id'] ?? null,
                    'sell_price' => $data['sell_price'],
                    'cost_price' => $data['cost_price'] ?? 0,
                    'stock' => $data['stock'] ?? 0,
                ]);

                $created++;
            }

            fclose($file);
            DB::commit();

            return response()->json([
                'success' => true,
                'created' => $created
            ]);
        } catch (\Exception $e) {
            DB::rollBack();

            return response()->json([
                'message' => 'Import gagal',
                'error' => $e->getMessage()
            ], 500);
        }
    }

    public function destroy($id)
{
    $product = Product::findOrFail($id);
    $product->update(['active' => 0]);

    return response()->json(['success' => true]);
}

    
}
