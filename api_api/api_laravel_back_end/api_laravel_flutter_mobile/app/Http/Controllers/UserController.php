<?php

namespace App\Http\Controllers;

use App\Models\User;
use App\Models\Etudiant;
use App\Models\Conseiller;
use App\Models\Appointments;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Hash;
use Illuminate\Support\Facades\Auth;
use Illuminate\Support\Facades\DB;
use Illuminate\Support\Facades\Log;
use Illuminate\Validation\ValidationException;

class UserController extends Controller
{
    public function index()
    {
        $user = Auth::user();
        $details = null;
 

        if ($user->type === 'etudiant') {
            $details = $user->etudiant;
        } elseif ($user->type === 'conseiller') {
            $details = $user->conseiller;

        }

        return response()->json([
            'user' => $user,
            'details' => $details,
           
        ]);
    }

     public function updateProfile(Request $request)
    {
         $user = Auth::user();
        $user->update($request->only('name', 'email'));

        if ($user->type === 'etudiant') {
          $user->etudiant->update($request->only('phone_number', 'gender', 'date_of_birth'));
        } elseif ($user->type === 'conseiller') {
            $user->conseiller->update($request->only('phone_number', 'gender', 'date_of_birth'));
         }

        return response()->json(['message' => 'Profile updated successfully']);
    }

    public function updateProfilePhoto(Request $request)
    {
        $request->validate([
            'profile_photo' => 'required|image|mimes:jpg,png,jpeg,gif,svg|max:2048',
        ]);
    
        $user = Auth::user();
    
        if ($request->hasFile('profile_photo')) {
            $file = $request->file('profile_photo');
            $path = $file->store('profile_photos', 'public');
    
            $user->profile_photo_path = $path;
            $user->save();
    
            // Construct the full URL
            $fullUrl = url(Storage::url($path));
        }
    
        return response()->json(['message' => 'Profile photo updated successfully', 'profile_photo_url' => $fullUrl]);
    }
    
    

    public function login(Request $request)
    {
        $request->validate([
            'email' => 'required|email',
            'password' => 'required',
        ]);

        $user = User::where('email', $request->email)->first();

        if (!$user || !Hash::check($request->password, $user->password)) {
            throw ValidationException::withMessages([
                'email' => ['The provided credentials are incorrect'],
            ]);
        }

        return $user->createToken($request->email)->plainTextToken;

        /*return response()->json([
            'token' => $token,
            'type' => $user->type, // Assuming 'type' is a column in the 'users' table
            'user' => [
                'id' => $user->id,
                'name' => $user->name,
                'email' => $user->email
            ]
        ]);*/
    }

    public function logout(Request $request)
    {
        $user = $request->user();
        $user->tokens()->where('id', $user->currentAccessToken()->id)->delete();

        return response()->json(['success' => 'Logout successfully!'], 200);
    }

    public function register(Request $request)
    {
        $request->validate([
            'name' => 'required|string',
            'email' => 'required|email',
            'password' => 'required',
        ]);

        $user = User::create([
            'name' => $request->name,
            'email' => $request->email,
            'type' => 'etudiant',
            'password' => Hash::make($request->password),
        ]);

        Etudiant::create([
            'etudiant_id' => $user->id,
            'status' => 'active',
        ]);

        return $user;
    }

    public function getConseillers()
    {
        // Récupérer tous les utilisateurs de type conseiller avec leurs informations de conseiller
        $conseillers = User::with('conseiller')->where('type', 'conseiller')->get();
    
        // Vérifiez que chaque utilisateur a les détails associés dans la relation conseiller
        $conseillerDetails = $conseillers->map(function($user) {
            return $user->conseiller;
        });
    
        return response()->json(
            $conseillers
        );
    }

    public function getEtudiants()
    {
        // Récupérer tous les utilisateurs de type conseiller avec leurs informations de conseiller
        $etudiants = User::with('etudiant')->where('type', 'etudiant')->get();
    
        // Vérifiez que chaque utilisateur a les détails associés dans la relation conseiller
        $etudiantDetails = $etudiants->map(function($user) {
            return $user->etudiant;
        });
    
        return response()->json(
            $etudiants
        );
    }
    
    


    public function getEtudiant()
    {
        // Récupérer tous les utilisateurs de type étudiant avec leurs informations d'étudiant
        $etudiants = User::with('etudiant')->where('type', 'etudiant')->get();

        return view('etudiants.etudiant')->with(['etudiants' => $etudiants]);
    }

    public function getConseiller()
    {
        // Récupérer tous les utilisateurs de type conseiller avec leurs informations de conseiller
        $conseillers = User::with('conseiller')->where('type', 'conseiller')->get();

        return view('conseillers.index')->with(['conseillers' => $conseillers]);
    }

   
}
