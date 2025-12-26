<?php

use Illuminate\Support\Facades\Route;

Route::get('/', function () {
    return response()->json([
        'message' => 'Laravel API - Use /api/* endpoints',
        'documentation' => url('/api/documentation')
    ]);
});
