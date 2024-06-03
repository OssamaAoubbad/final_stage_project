<!DOCTYPE html>
<html lang="fr">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1">
    <title>Cellule d'Écoute - École Supérieure de Technologie</title>
    <!-- Bootstrap CSS -->
    <link href="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/css/bootstrap.min.css" rel="stylesheet">
    <style>
        body {
            font-family: 'Arial', sans-serif;
        }
        .header {
            background-color: #ff6a00;
            color: white;
            padding: 20px 0;
        }
        .header h1 {
            margin: 0;
        }
        .content-section {
            padding: 40px 0;
        }
        .stats-card {
            background-color: #f8f9fa;
            border: 1px solid #dee2e6;
            border-radius: 5px;
            padding: 20px;
            margin-bottom: 20px;
        }
    </style>
</head>
<body>

<!-- Header -->
<header class="header text-center">
    <div class="container">
        <h1>Cellule d'Écoute</h1>
        <p>École Supérieure de Technologie</p>
        <a href="{{ route('login') }}" class="btn btn-primary mt-4">Connexion</a>

    </div>
</header>

<!-- About Section -->
<section class="content-section bg-light text-center">
    <div class="container">
        <h2>À Propos de Nous</h2>
        <p class="lead">La Cellule d'Écoute est un espace dédié à l'écoute et au soutien des étudiants. Elle offre un cadre confidentiel et bienveillant pour discuter de leurs préoccupations et défis personnels ou académiques.</p>
    </div>
</section>

<!-- Statistics Section -->
<section class="content-section text-center">
    <div class="container">
        <h2>Statistiques</h2>
        <div class="row">
            <div class="col-md-4">
                <div class="stats-card">
                    <h5>Conseillers</h5>
                    <p>{{ $conseillersCount }}</p>
                </div>
            </div>
            <div class="col-md-4">
                <div class="stats-card">
                    <h5>Étudiants</h5>
                    <p>{{ $etudiantsCount }}</p>
                </div>
            </div>
            <div class="col-md-4">
                <div class="stats-card">
                    <h5>Événements</h5>
                    <p>{{ $events->count() }}</p>
                </div>
            </div>
        </div>
    </div>
</section>

<!-- Services Section -->
<section class="content-section bg-light text-center">
    <div class="container">
        <h2>Services Offerts</h2>
        <p class="lead">Nous offrons divers services tels que le conseil académique, le soutien psychologique, et l'aide à l'orientation professionnelle.</p>
        <div class="row mt-4">
            <div class="col-md-4">
                <div class="card">
                    <div class="card-body">
                        <h5 class="card-title">Conseil Académique</h5>
                        <p class="card-text">Des conseils pour améliorer vos performances académiques.</p>
                    </div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="card">
                    <div class="card-body">
                        <h5 class="card-title">Soutien Psychologique</h5>
                        <p class="card-text">Un espace pour parler de vos préoccupations personnelles et émotionnelles.</p>
                    </div>
                </div>
            </div>
            <div class="col-md-4">
                <div class="card">
                    <div class="card-body">
                        <h5 class="card-title">Orientation Professionnelle</h5>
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
        <h2>Événements</h2>
        <div class="row">
            @foreach ($events as $event)
                <div class="col-md-4">
                    <div class="card">
                        <div class="card-body">
                            <h5 class="card-title">{{ $event->title }}</h5>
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
<section class="content-section bg-light text-center">
    <div class="container">
        <h2>Contactez-Nous</h2>
        <p class="lead">Pour plus d'informations ou pour prendre rendez-vous, veuillez nous contacter via notre adresse email ou notre numéro de téléphone.</p>
        <button class="btn btn-primary mt-4">Nous Contacter</button>
    </div>
</section>

<!-- Bootstrap JS -->
<script src="https://code.jquery.com/jquery-3.5.1.slim.min.js"></script>
<script src="https://cdn.jsdelivr.net/npm/@popperjs/core@2.5.4/dist/umd/popper.min.js"></script>
<script src="https://stackpath.bootstrapcdn.com/bootstrap/4.5.2/js/bootstrap.min.js"></script>
</body>
</html>
