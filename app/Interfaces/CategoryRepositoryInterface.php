<?php

namespace App\Interfaces;

interface CategoryRepositoryInterface extends RepositoryInterface
{
    public function findByName(string $name);
    public function searchCategories(string $query);
}
