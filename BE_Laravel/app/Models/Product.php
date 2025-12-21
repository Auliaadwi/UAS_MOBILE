<?php

namespace App\Models;

use Illuminate\Database\Eloquent\Model;

class Product extends Model
{

    protected $fillable = [
        'sku',
        'name',
        'category_id',
        'cost_price',
        'sell_price',
        'stock',
        'unit',
        'image',
        'active'
    ];

    protected $casts = [
        'cost_price' => 'decimal:2',
        'sell_price' => 'decimal:2',
        'active' => 'boolean',
    ];

    protected $attributes = [
        'unit' => 'pcs',
        'active' => 1,
        'stock' => 0,
        'cost_price' => 0,
    ];

    public function category()
    {
        return $this->belongsTo(Category::class);
    }

    public function stockMovements()
    {
        return $this->hasMany(StockMovement::class);
    }
}
