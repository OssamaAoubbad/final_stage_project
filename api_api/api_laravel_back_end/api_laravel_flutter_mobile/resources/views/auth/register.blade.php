<!-- resources/views/auth/register.blade.php -->

<x-guest-layout>
    <x-authentication-card>
        <x-slot name="logo">
            <x-authentication-card-logo />
        </x-slot>

        <x-validation-errors class="mb-4" />

        <div>
            @livewire('registration-form')
        </div>
    </x-authentication-card>
</x-guest-layout>
