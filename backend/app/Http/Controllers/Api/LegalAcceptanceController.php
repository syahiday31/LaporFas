<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class LegalAcceptanceController extends Controller
{
    public function index(Request $request)
    {
        $acceptances = $request->user()
            ->legalAcceptances()
            ->get();

        return response()->json([
            'success' => true,
            'data' => $acceptances,
        ]);
    }
}
