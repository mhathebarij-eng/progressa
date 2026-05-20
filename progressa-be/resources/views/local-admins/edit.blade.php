@extends('local-admins.layout')

@section('content')
<div class="bg-white rounded shadow p-6 max-w-lg mx-auto">
    <div class="flex items-center justify-between mb-6">
        <h2 class="text-xl font-medium">Edit Admin</h2>
        <a href="{{ route('local-admins.index') }}" class="text-sm text-gray-500 hover:underline">Cancel</a>
    </div>

    @if ($errors->any())
        <div class="bg-red-50 border border-red-200 text-red-600 text-sm px-4 py-3 rounded mb-4">
            <ul class="list-disc pl-5">
                @foreach ($errors->all() as $error)
                    <li>{{ $error }}</li>
                @endforeach
            </ul>
        </div>
    @endif

    <form action="{{ route('local-admins.update', $admin->id) }}" method="POST" class="space-y-4">
        @csrf
        @method('PUT')
        <div>
            <label class="block text-sm font-medium mb-1">First Name</label>
            <input type="text" name="first_name" value="{{ old('first_name', $admin->first_name) }}" required class="w-full border border-gray-300 rounded px-3 py-2 text-sm focus:outline-none focus:border-black">
        </div>
        <div>
            <label class="block text-sm font-medium mb-1">Last Name</label>
            <input type="text" name="last_name" value="{{ old('last_name', $admin->last_name) }}" required class="w-full border border-gray-300 rounded px-3 py-2 text-sm focus:outline-none focus:border-black">
        </div>
        <div>
            <label class="block text-sm font-medium mb-1">Email</label>
            <input type="email" name="email" value="{{ old('email', $admin->email) }}" required class="w-full border border-gray-300 rounded px-3 py-2 text-sm focus:outline-none focus:border-black">
        </div>
        <div>
            <label class="block text-sm font-medium mb-1">Password</label>
            <input type="password" name="password" class="w-full border border-gray-300 rounded px-3 py-2 text-sm focus:outline-none focus:border-black" placeholder="Leave blank to keep unchanged">
        </div>
        <button type="submit" class="w-full bg-black text-white rounded px-4 py-2 hover:bg-gray-800 transition">Update Admin</button>
    </form>
</div>
@endsection
