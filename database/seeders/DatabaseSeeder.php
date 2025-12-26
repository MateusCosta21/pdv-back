<?php

namespace Database\Seeders;

use Illuminate\Database\Seeder;
use App\Models\User;
use App\Models\Product;
use Illuminate\Support\Facades\Hash;

class DatabaseSeeder extends Seeder
{
    /**
     * Seed the application's database.
     */
    public function run(): void
    {
        // Criar usuário de teste
        User::create([
            'name' => 'Admin User',
            'email' => 'admin@example.com',
            'password' => Hash::make('password123'),
        ]);

        // Criar produtos de exemplo
        Product::create([
            'name' => 'Notebook Dell',
            'description' => 'Notebook Dell Inspiron 15, Intel Core i7, 16GB RAM, 512GB SSD',
            'price' => 3499.99,
            'stock' => 15,
            'sku' => 'NOTE-DELL-001',
        ]);

        Product::create([
            'name' => 'Mouse Logitech MX Master',
            'description' => 'Mouse sem fio Logitech MX Master 3, ergonômico, recarregável',
            'price' => 449.90,
            'stock' => 50,
            'sku' => 'MOUSE-LOG-001',
        ]);

        Product::create([
            'name' => 'Teclado Mecânico Keychron K2',
            'description' => 'Teclado mecânico sem fio, switches Gateron Brown, RGB',
            'price' => 599.00,
            'stock' => 30,
            'sku' => 'TEC-KEY-001',
        ]);

        Product::create([
            'name' => 'Monitor LG UltraWide 29"',
            'description' => 'Monitor LG 29" UltraWide, Full HD, IPS, 75Hz',
            'price' => 1299.99,
            'stock' => 20,
            'sku' => 'MON-LG-001',
        ]);

        Product::create([
            'name' => 'Webcam Logitech C920',
            'description' => 'Webcam Full HD 1080p, microfone embutido',
            'price' => 389.90,
            'stock' => 40,
            'sku' => 'WEB-LOG-001',
        ]);
    }
}
