<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Category;
use App\Models\Country;
use App\Models\GoGroup;
use Illuminate\Http\Request;

class GoGroupController extends Controller
{
    public function index(Request $request)
    {
        $query = GoGroup::with(['seller:id,name', 'country:id,name,code', 'category:id,name'])
            ->withCount('members');

        if ($request->filled('country_id')) {
            $query->where('country_id', $request->country_id);
        }

        if ($request->filled('category_id')) {
            $query->where('category_id', $request->category_id);
        }

        if ($request->filled('search')) {
            $query->where('name', 'like', '%' . $request->search . '%');
        }

        return response()->json([
            'countries' => Country::all(),
            'categories' => Category::all(),
            'groups' => $query->orderByDesc('rating')->get(),
        ]);
    }

    public function show(GoGroup $goGroup)
    {
        $goGroup->load(['seller:id,name', 'country:id,name,code', 'category:id,name'])
                ->loadCount('members');

        return response()->json(['group' => $goGroup]);
    }

    public function join(Request $request, GoGroup $goGroup)
    {
        $goGroup->members()->syncWithoutDetaching([$request->user()->id]);

        return response()->json([
            'message' => 'Berhasil bergabung ke ' . $goGroup->name,
            'members_count' => $goGroup->members()->count(),
        ]);
    }

    public function leave(Request $request, GoGroup $goGroup)
    {
        $goGroup->members()->detach($request->user()->id);

        return response()->json([
            'message' => 'Berhasil keluar dari ' . $goGroup->name,
            'members_count' => $goGroup->members()->count(),
        ]);
    }
}