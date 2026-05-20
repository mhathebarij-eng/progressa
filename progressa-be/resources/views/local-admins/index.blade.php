@extends('local-admins.layout')

@section('content')
<div class="flex justify-between items-center mb-4">
    <h2 class="text-xl font-medium">Administrators</h2>
    <a href="{{ route('local-admins.create') }}" class="bg-black text-white px-4 py-2 rounded text-sm hover:bg-gray-800 transition">Create New Admin</a>
</div>

<div class="bg-white rounded shadow overflow-hidden">
    <table class="w-full text-left border-collapse">
        <thead>
            <tr class="bg-gray-100 border-b border-gray-200 text-sm">
                <th class="p-4 font-medium">ID</th>
                <th class="p-4 font-medium">Name</th>
                <th class="p-4 font-medium">Email</th>
                <th class="p-4 font-medium">Actions</th>
            </tr>
        </thead>
        <tbody>
            @forelse ($admins as $admin)
            <tr class="border-b border-gray-100 hover:bg-gray-50">
                <td class="p-4 text-sm">{{ $admin->id }}</td>
                <td class="p-4 text-sm">{{ $admin->first_name }} {{ $admin->last_name }}</td>
                <td class="p-4 text-sm text-gray-500">{{ $admin->email }}</td>
                <td class="p-4 flex gap-2">
                    <a href="{{ route('local-admins.edit', $admin->id) }}" class="text-blue-600 hover:underline text-sm border border-blue-600 px-2 py-1 rounded">Edit</a>
                    <form action="{{ route('local-admins.destroy', $admin->id) }}" method="POST" onsubmit="return confirm('Are you sure you want to delete this admin?');">
                        @csrf
                        @method('DELETE')
                        <button type="submit" class="text-red-600 hover:underline text-sm border border-red-600 px-2 py-1 rounded">Delete</button>
                    </form>
                </td>
            </tr>
            @empty
            <tr>
                <td colspan="4" class="p-4 text-center text-gray-500 text-sm">No administrators found.</td>
            </tr>
            @endforelse
        </tbody>
    </table>
</div>
@endsection
