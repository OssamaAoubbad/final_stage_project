<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Cellule d'Écoute - École Supérieure de Technologie</title>
    <!-- Bootstrap CSS -->
    <link href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css" rel="stylesheet">
    <!-- Tailwind CSS -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/tailwindcss/2.2.19/tailwind.min.css" rel="stylesheet">
    <!-- AOS CSS for animations -->
    <link href="https://cdnjs.cloudflare.com/ajax/libs/aos/2.3.4/aos.css" rel="stylesheet">
    <style>
        body {
            font-family: 'Arial', sans-serif;
            background-color: #f9f9f9;
        }
        .header {
            background: linear-gradient(to right, #ab4e0b, #ff4500);
            color: white;
            padding: 40px 0;
            box-shadow: 0 4px 8px rgba(0, 0, 0, 0.2);
        }
        .header h1 {
            margin: 0;
            font-size: 3em;
        }
        .content-section {
            padding: 60px 0;
        }
        .stats-card {
            background-color: #fff;
            border: 1px solid #dee2e6;
            border-radius: 10px;
            padding: 30px;
            margin-bottom: 20px;
            transition: transform 0.3s;
        }
        .stats-card:hover {
            transform: translateY(-10px);
        }
        .card-body h5 {
            color: #ff6a00;
        }
        .btn-primary {
            background-color: #ff6a00;
            border-color: #ff6a00;
        }
        .btn-primary:hover {
            background-color: #e65c00;
            border-color: #e65c00;
        }
    </style>
</head>
<body class="bg-gray-100">

<!-- Header -->
<header class="header text-center" data-aos="fade-down">
    <div class="container">
        <h1>Cellule d'Écoute</h1>
        <p>École Supérieure de Technologie</p>
        <a href="{{ route('login') }}" class="btn btn-primary mt-4">Connexion</a>
    </div>
</header>

<!-- About Section -->
<section class="content-section bg-light text-center" data-aos="fade-up">
    <div class="container">
        <h2 class="text-3xl font-bold mb-4">À Propos de Nous</h2>
        <p class="lead">La Cellule d'Écoute est un espace dédié à l'écoute et au soutien des étudiants. Elle offre un cadre confidentiel et bienveillant pour discuter de leurs préoccupations et défis personnels ou académiques.</p>
    </div>
</section>

<!-- Statistics Section -->
<section class="content-section text-center">
    <div class="container">
        <h2 class="text-3xl font-bold mb-4">Statistiques</h2>
        <div class="row">
            <div class="col-md-4" data-aos="zoom-in">
                <div class="stats-card shadow-lg p-5 rounded-lg">
                    <h5 class="text-xl font-semibold">Conseillers</h5>
                    <p>{{ $conseillersCount }}</p>
                </div>
            </div>
            <div class="col-md-4" data-aos="zoom-in" data-aos-delay="100">
                <div class="stats-card shadow-lg p-5 rounded-lg">
                    <h5 class="text-xl font-semibold">Étudiants</h5>
                    <p>{{ $etudiantsCount }}</p>
                </div>
            </div>
            <div class="col-md-4" data-aos="zoom-in" data-aos-delay="200">
                <div class="stats-card shadow-lg p-5 rounded-lg">
                    <h5 class="text-xl font-semibold">Événements</h5>
                    <p>{{ $events->count() }}</p>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- Services Section -->
<section class="content-section bg-light text-center">
    <div class="container">
        <h2 class="text-3xl font-bold mb-4">Services Offerts</h2>
        <p class="lead">Nous offrons divers services tels que le conseil académique, le soutien psychologique, et l'aide à l'orientation professionnelle.</p>
        <div class="row mt-4">
            <div class="col-md-4" data-aos="fade-right">
                <div class="card shadow-lg">
                    <div class="card-body">
                        <h5 class="card-title text-xl font-semibold">Conseil Académique</h5>
                        <p class="card-text">Des conseils pour améliorer vos performances académiques.</p>
                    </div>
                </div>
            </div>
            <div class="col-md-4" data-aos="fade-up">
                <div class="card shadow-lg">
                    <div class="card-body">
                        <h5 class="card-title text-xl font-semibold">Soutien Psychologique</h5>
                        <p class="card-text">Un espace pour parler de vos préoccupations personnelles et émotionnelles.</p>
                    </div>
                </div>
            </div>
            <div class="col-md-4" data-aos="fade-left">
                <div class="card shadow-lg">
                    <div class="card-body">
                        <h5 class="card-title text-xl font-semibold">Orientation Professionnelle</h5>
                        <p class="card-text">Aide à l'orientation et préparation pour votre future carrière.</p>
                    </div>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- Events Section -->
<section class="content-section text-center">
    <div class="container">
        <h2 class="text-3xl font-bold mb-4">Événements</h2>
        <div class="row">
            @foreach ($events as $event)
                <div class="col-md-4" data-aos="flip-left">
                    <div class="card shadow-lg">
                        <div class="card-body">
                            <h5 class="card-title text-xl font-semibold">{{ $event->title }}</h5>
                            <p class="card-text">{{ $event->description }}</p>
                            <p class="card-text"><small class="text-muted">Date: {{ $event->date }}</small></p>
                        </div>
                    </div>
                </div>
            @endforeach
        </div>
    </div>
</section>

<!-- Contact Section -->
<section class="content-section bg-light text-center" data-aos="fade-up">
    <div class="container">
        <h2 class="text-3xl font-bold mb-4">Contactez-Nous</h2>
        <p class="lead">Pour plus d'informations ou pour prendre rendez-vous, veuillez nous contacter via notre adresse email ou notre numéro de téléphone.</p>
        <button class="btn btn-primary mt-4">Nous Contacter</button>
    </div>
</section>

<!-- Bootstrap JS -->
<script src="https://code.jquery.com/jquery-3.5.1.slim.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/@popperjs/core@2.5.4/dist/umd/popper.min.js"></script>
<script src="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/js/bootstrap.min.js"></script>
<!-- AOS JS for animations -->
<script src="https://cdnjs.cloudflare.com/ajax/libs/aos/2.3.4/aos.js"></script>
<script>
    AOS.init();
</script>
</body>
</html>
