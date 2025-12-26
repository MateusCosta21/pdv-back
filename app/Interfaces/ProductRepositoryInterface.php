<?php

namespace App\Interfaces;

interface ProductRepositoryInterface extends RepositoryInterface
{
    public function findByName(string $name);
    public function searchProducts(string $query);
}
