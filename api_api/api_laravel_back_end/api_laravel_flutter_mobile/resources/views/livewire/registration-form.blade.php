<!-- resources/views/livewire/registration-form.blade.php -->

<form wire:submit.prevent="register">
    @csrf

    <!-- Name Input -->
    <div>
        <x-label for="name" value="{{ __('Name') }}" />
        <x-input id="name" wire:model.defer="name" type="text" required autofocus autocomplete="name" />
        @error('name') <span class="error">{{ $message }}</span> @enderror
    </div>

    <!-- Email Input -->
    <div class="mt-4">
        <x-label for="email" value="{{ __('Email') }}" />
        <x-input id="email" wire:model.defer="email" type="email" required autocomplete="email" />
        @error('email') <span class="error">{{ $message }}</span> @enderror
    </div>

    <!-- Password Input -->
    <div class="mt-4">
        <x-label for="password" value="{{ __('Password') }}" />
        <x-input id="password" wire:model.defer="password" type="password" required autocomplete="new-password" />
        @error('password') <span class="error">{{ $message }}</span> @enderror
    </div>

    <!-- Confirm Password Input -->
    <div class="mt-4">
        <x-label for="password_confirmation" value="{{ __('Confirm Password') }}" />
        <x-input id="password_confirmation" wire:model.defer="password_confirmation" type="password" required autocomplete="new-password" />
        @error('password_confirmation') <span class="error">{{ $message }}</span> @enderror
    </div>

    <!-- Terms and Privacy Policy -->
    @if (Laravel\Jetstream\Jetstream::hasTermsAndPrivacyPolicyFeature())
        <div class="mt-4">
            <x-label for="terms">
                <div class="flex items-center">
                    <x-checkbox name="terms" id="terms" wire:model.defer="terms" required />
                    <div class="ml-2">
                        {!! __('I agree to the :terms_of_service and :privacy_policy', [
                                'terms_of_service' => '<a target="_blank" href="'.route('terms.show').'" class="underline text-sm text-gray-600 hover:text-gray-900 rounded-md focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500">'.__('Terms of Service').'</a>',
                                'privacy_policy' => '<a target="_blank" href="'.route('policy.show').'" class="underline text-sm text-gray-600 hover:text-gray-900 rounded-md focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500">'.__('Privacy Policy').'</a>',
                        ]) !!}
                    </div>
                </div>
            </x-label>
        </div>
    @endif

    <!-- Submit Button -->
    <div class="flex items-center justify-end mt-4">
        <a class="underline text-sm text-gray-600 hover:text-gray-900 rounded-md focus:outline-none focus:ring-2 focus:ring-offset-2 focus:ring-indigo-500" href="{{ route('login') }}">
            {{ __('Already registered?') }}
        </a>

        <x-button class="ml-4">
            {{ __('Register') }}
        </x-button>
    </div>
</form>
