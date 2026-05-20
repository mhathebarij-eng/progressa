<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Models\Role;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;

class LocalAdminController extends Controller
{
    private function getAdminRoleId()
    {
        $role = Role::where('slug', 'admin')->first();
        return $role ? $role->id : null;
    }

    public function index()
    {
        $adminRoleId = $this->getAdminRoleId();
        $admins = User::where('role_id', $adminRoleId)->get();
        return view('local-admins.index', compact('admins'));
    }

    public function create()
    {
        return view('local-admins.create');
    }

    public function store(Request $request)
    {
        $request->validate([
            'first_name' => 'required|string|max:255',
            'last_name' => 'required|string|max:255',
            'email' => 'required|string|email|max:255|unique:users',
            'password' => 'required|string|min:6',
        ]);

        $adminRoleId = $this->getAdminRoleId();

        User::create([
            'first_name' => $request->first_name,
            'last_name' => $request->last_name,
            'email' => $request->email,
            'password' => Hash::make($request->password),
            'role_id' => $adminRoleId,
            'status' => 'active',
        ]);

        return redirect()->route('local-admins.index')->with('success', 'Admin created successfully.');
    }

    public function edit(User $local_admin)
    {
        return view('local-admins.edit', ['admin' => $local_admin]);
    }

    public function update(Request $request, User $local_admin)
    {
        $request->validate([
            'first_name' => 'required|string|max:255',
            'last_name' => 'required|string|max:255',
            'email' => 'required|string|email|max:255|unique:users,email,' . $local_admin->id,
            'password' => 'nullable|string|min:6',
        ]);

        $local_admin->first_name = $request->first_name;
        $local_admin->last_name = $request->last_name;
        $local_admin->email = $request->email;
        
        if ($request->filled('password')) {
            $local_admin->password = Hash::make($request->password);
        }

        $local_admin->save();

        return redirect()->route('local-admins.index')->with('success', 'Admin updated successfully.');
    }

    public function destroy(User $local_admin)
    {
        $local_admin->delete();
        return redirect()->route('local-admins.index')->with('success', 'Admin deleted successfully.');
    }
}
