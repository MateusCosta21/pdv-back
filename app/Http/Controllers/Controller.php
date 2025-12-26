<?php

namespace App\Http\Controllers;

/**
 * @OA\Info(
 *     title="Laravel PDV API",
 *     version="1.0.0",
 *     description="API para sistema de PDV (Ponto de Venda)",
 *     @OA\Contact(
 *         email="contato@example.com"
 *     )
 * )
 *
 * @OA\Server(
 *     url="http://localhost:8033/api",
 *     description="API Server"
 * )
 *
 * @OA\SecurityScheme(
 *     securityScheme="sanctum",
 *     type="http",
 *     scheme="bearer",
 *     bearerFormat="JWT"
 * )
 */
abstract class Controller
{
    //
}
