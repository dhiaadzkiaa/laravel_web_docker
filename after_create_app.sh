#!/bin/bash
set -e
if [ -f artisan ]; then
  cat > routes/web.php <<'PHP'
<?php
use Illuminate\Support\Facades\Route;
use App\Http\Controllers\UsersController;
Route::get('/', fn() => redirect('/users'));
Route::resource('users', UsersController::class);
PHP

  mkdir -p app/Http/Controllers
  cat > app/Http/Controllers/UsersController.php <<'PHP'
<?php
namespace App\Http\Controllers;
use Illuminate\Http\Request;
use App\Models\User;

class UsersController extends Controller {
  public function index() {
    $users = User::orderBy('id')->get();
    return view('users.index', compact('users'));
  }
  public function create() { return view('users.form', ['user'=>new User(),'action'=>'create']); }
  public function store(Request $r) {
    $data=$r->validate(['name'=>'required','email'=>'required|email|unique:users','password'=>'required|min:6']);
    $data['password']=bcrypt($data['password']); User::create($data);
    return redirect()->route('users.index')->with('success','User berhasil ditambahkan');
  }
  public function edit($id) {
    $u=User::findOrFail($id);
    return view('users.form',['user'=>$u,'action'=>'edit']);
  }
  public function update(Request $r,$id) {
    $u=User::findOrFail($id);
    $data=$r->validate(['name'=>'required','email'=>'required|email|unique:users,email,'.$u->id,'password'=>'nullable|min:6']);
    if($r->password)$data['password']=bcrypt($r->password); else unset($data['password']);
    $u->update($data);
    return redirect()->route('users.index')->with('success','User berhasil diperbarui');
  }
  public function destroy($id){
    User::findOrFail($id)->delete();
    return redirect()->route('users.index')->with('success','User dihapus');
  }
}
PHP

  mkdir -p resources/views/layouts
  cat > resources/views/layouts/app.blade.php <<'HTML'
<!doctype html>
<html lang="en">
  <head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>{{ config('app.name','Laravel') }}</title>
    <link rel="stylesheet" href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css">
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
      body { background-color:#f8faff; }
      .table-hover tbody tr:hover { background-color:#eef4ff; }
      .card { border-radius:12px; box-shadow:0 2px 8px rgba(0,0,0,0.05); }
      .card-header { background-color:#007bff; color:white; font-weight:bold; text-align:center; }
      .btn i { margin-right:4px; }
    </style>
  </head>
  <body>
    <div class="container mt-5">
      @yield('content')
    </div>
  </body>
</html>
HTML

  mkdir -p resources/views/users
  cat > resources/views/users/index.blade.php <<'HTML'
@extends('layouts.app')
@section('content')
<div class="card">
  <div class="card-header d-flex justify-content-between align-items-center">
    <h4 class="mb-0">📋 Daftar User</h4>
    <a href="{{ route('users.create') }}" class="btn btn-primary btn-sm"><i class="fa fa-plus"></i> Tambah User</a>
  </div>
  <div class="card-body">
    @if(session('success'))<div class="alert alert-success">{{session('success')}}</div>@endif
    <table class="table table-bordered table-hover">
      <thead class="thead-light">
        <tr>
          <th>No</th><th>Nama</th><th>Email</th><th>Aksi</th>
        </tr>
      </thead>
      <tbody>
        @foreach($users as $u)
        <tr>
          <td>{{ $loop->iteration }}</td>
          <td>{{ $u->name }}</td>
          <td>{{ $u->email }}</td>
          <td>
            <a href="{{ route('users.edit',$u->id) }}" class="btn btn-warning btn-sm text-white"><i class="fa fa-pen"></i> Edit</a>
            <form action="{{ route('users.destroy',$u->id) }}" method="POST" style="display:inline" onsubmit="return confirm('Hapus user ini?')">
              @csrf @method('DELETE')
              <button class="btn btn-danger btn-sm"><i class="fa fa-trash"></i> Hapus</button>
            </form>
          </td>
        </tr>
        @endforeach
      </tbody>
    </table>
  </div>
</div>
@endsection
HTML

  cat > resources/views/users/form.blade.php <<'HTML'
@extends('layouts.app')
@section('content')
<div class="card">
  <div class="card-header">
    <h4 class="mb-0">{{ $action=='create' ? '➕ Tambah User' : '✏️ Edit User' }}</h4>
  </div>
  <div class="card-body">
    @if($errors->any())
      <div class="alert alert-danger"><ul>@foreach($errors->all() as $e)<li>{{ $e }}</li>@endforeach</ul></div>
    @endif
    <form method="POST" action="{{ $action=='create' ? route('users.store') : route('users.update',$user->id) }}">
      @csrf
      @if($action!='create')@method('PUT')@endif
      <div class="form-group"><label>Nama</label><input type="text" name="name" class="form-control" value="{{ old('name',$user->name) }}"></div>
      <div class="form-group"><label>Email</label><input type="email" name="email" class="form-control" value="{{ old('email',$user->email) }}"></div>
      <div class="form-group"><label>Password {{ $action=='edit' ? '(kosongkan jika tidak diubah)' : '' }}</label><input type="password" name="password" class="form-control"></div>
      <button class="btn btn-success"><i class="fa fa-save"></i> Simpan</button>
      <a href="{{ route('users.index') }}" class="btn btn-secondary"><i class="fa fa-arrow-left"></i> Kembali</a>
    </form>
  </div>
</div>
@endsection
HTML

  echo "Styled CRUD views generated"
fi