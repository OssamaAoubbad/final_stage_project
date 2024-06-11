<?php

namespace App\Http\Livewire;

use Livewire\Component;

class EmailValidation extends Component
{
    public $email = '';

    protected $rules = [
        'email' => 'required|email', // Validates that the input is required and must be a valid email
    ];

    public function updated($propertyName)
    {
        $this->validateOnly($propertyName);
    }

    public function submit()
    {
        $validatedData = $this->validate(); // Validates input against the rules and stores the result

        // Example of processing the email:
        // Here you could send the email to another service, store it in your database, or any other process
        \Log::info("A valid email was submitted: " . $this->email);

        // Reset the form or provide a success message
        $this->email = '';
        session()->flash('message', 'Email successfully validated and processed!');
    }

    public function render()
    {
        return view('livewire.email-validation');
    }
}
