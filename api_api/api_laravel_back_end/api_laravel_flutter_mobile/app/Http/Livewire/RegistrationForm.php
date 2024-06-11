<?php
namespace App\Http\Livewire;

use Livewire\Component;
use App\Models\User;
use Illuminate\Support\Facades\Hash;
use App\Notifications\VerifyEmailNotification;

class RegistrationForm extends Component
{
    public $name = '';
    public $email = '';
    public $password = '';
    public $password_confirmation = '';

    protected $rules = [
        'name' => 'required|string|max:255',
        'email' => 'required|email|unique:users,email',
        'password' => 'required|string|min:8|confirmed',
    ];

    public function register()
    {
        $validatedData = $this->validate();

        // Créez l'utilisateur
        $user = User::create([
            'name' => $this->name,
            'email' => $this->email,
            'password' => Hash::make($this->password),
        ]);

        // Envoyer l'email de vérification
        $user->notify(new VerifyEmailNotification());

        // Authentifier l'utilisateur
        auth()->login($user);

        return redirect(route('dashboard')); // Redirection après l'inscription
    }

    public function render()
    {
        return view('livewire.registration-form');
    }
}
