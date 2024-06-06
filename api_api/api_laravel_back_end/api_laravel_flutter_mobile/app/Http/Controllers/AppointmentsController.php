<?php

namespace App\Http\Controllers;
use App\Models\User;
use App\Models\Etudiant;
use App\Models\Conseiller;
use Illuminate\Http\Request;
use App\Models\Appointments;
use Illuminate\Support\Facades\Auth;
use App\Events\AppointmentCreated;
use App\Events\AppointmentUpdated;
use App\Events\AppointmentCanceled;



class AppointmentsController extends Controller
{
     /**
     * Display a listing of the resource.
     *
     * @return \Illuminate\Http\Response
     */
    public function index()
{
    $user = Auth::user();

    // Check if the user is an etudiant or a conseiller
    if ($user->type == 'etudiant') {
        // Fetch appointments where the user is the etudiant
        $appointments = Appointments::where('etudiant_id', $user->id)->get();
    } else if ($user->type == 'conseiller') {
        // Fetch appointments where the user is the conseiller
        $appointments = Appointments::where('cons_id', $user->id)->get();
    } else {
        return response()->json(['error' => 'Invalid user type'], 400);
    }

    // Fetch all conseillers and etudiants to add their details to the appointments
    $conseillers = User::where('type', 'conseiller')->get()->keyBy('id');
    $etudiants = User::where('type', 'etudiant')->get()->keyBy('id');

    foreach ($appointments as $appointment) {
        if ($user->type == 'etudiant') {
            // Add conseiller details to the appointment
            if ($conseillers->has($appointment->cons_id)) {
                $conseiller = $conseillers->get($appointment->cons_id);
                $details = $conseiller->conseiller;
                $appointment['conseiller_name'] = $conseiller->name;
                $appointment['conseiller_profile'] = $conseiller->profile_photo_url;
                $appointment['category'] = $details->category ?? 'No Category'; // Assurez-vous d'inclure la catégorie
            }
        } else if ($user->type == 'conseiller') {
            // Add etudiant details to the appointment
            if ($etudiants->has($appointment->etudiant_id)) {
                $etudiant = $etudiants->get($appointment->etudiant_id);
                $appointment['etudiant_name'] = $etudiant->name;
                $appointment['etudiant_profile'] = $etudiant->profile_photo_url;
                $appointment['etudiant_email'] = $etudiant->email;
            }
        }
    }

    return response()->json($appointments); // Return the data in JSON format
}


    /**
     * Show the form for creating a new resource.
     *
     * @return \Illuminate\Http\Response
     */
    public function create()
    {
        //
    }

    /**
     * Store a newly created resource in storage.
     *
     * @param  \Illuminate\Http\Request  $request
     * @return \Illuminate\Http\Response
     */
    public function store(Request $request)
    {
        $appointment=new Appointments();
        $appointment->etudiant_id= Auth::user()->id;
        $appointment->cons_id=$request->get('conseiller_id');
        $appointment->date=$request->get('date');
        $appointment->day=$request->get('day');
        $appointment->time=$request->get('time');
        $appointment->status='upcoming';
        $appointment->save();
         // Trigger the event
         event(new AppointmentCreated($appointment));
         return response()->json(['success'=>'new Appointment has been made successfuly'],200);


        


    }

    /**
     * Display the specified resource.
     *
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function show($id)
    {
        //
    }

    /**
     * Show the form for editing the specified resource.
     *
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function edit($id)
    {
        //
    }

    /**
     * Update the specified resource in storage.
     *
     * @param  \Illuminate\Http\Request  $request
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function update(Request $request, $id)
{
    $appointment = Appointments::findOrFail($id);
    if ($request->has('date')) {
        $appointment->date = $request->get('date');
    }

    if ($request->has('day')) {
        $appointment->day = $request->get('day');
    }

    if ($request->has('time')) {
        $appointment->time = $request->get('time');
    }

    if ($request->has('status')) {
        $appointment->status = $request->get('status');
        event(new AppointmentCanceled($appointment));

    }else{
        event(new AppointmentUpdated($appointment));

    }

    $appointment->save();



    return response()->json(['success' => 'Appointment updated successfully'], 200);
}

    /**
     * Remove the specified resource from storage.
     *
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function destroy($id)
{
    $appointment = Appointments::findOrFail($id);
    $appointment->delete();


    return response()->json(['success' => 'Appointment deleted successfully'], 200);
}
    /**
     * Remove the specified resource from storage.
     *
     * @param  int  $id
     * @return \Illuminate\Http\Response
     */
    public function getAppointments()
    {
         // Récupérer tous les rendez-vous avec les informations sur les étudiants et les conseillers associés
         $appointments = Appointments::with(['etudiant', 'conseiller'])->get();
    
    // Renvoyer les données à la vue
    return view('appointments.appointment')->with('appointments', $appointments);
    }
}
