<?php
/**
 * CIS 344 — Pharmacy Portal 2.0 (STUDENT STARTER)
 * Controller / routing layer. Complete the marked TODO actions.
 * The original project's templates are NOT included in these two PHP files.
 * Keep or create the referenced templates as part of your implementation.
 */
require_once __DIR__ . '/PharmacyDatabase.php';

class PharmacyPortal
{
    private PharmacyDatabase $db;

    public function __construct()
    {
        $this->db = new PharmacyDatabase();
    }

    public function handleRequest(): void
    {
        $action = $_GET['action'] ?? 'home';
        try {
            switch ($action) {
                case 'addPrescription':
                    $this->addPrescription();
                    break;
                case 'viewPrescription':
                    $this->viewPrescriptions();
                    break;
                case 'viewInventory':
                    $this->viewInventory();
                    break;
                case 'addUser':
                    $this->addUser();
                    break;
                case 'patientHistory':
                    $this->patientHistory();
                    break;
                case 'lowStock':
                    $this->lowStock();
                    break;
                case 'processSale':
                    $this->processSale();
                    break;
                default:
                    $this->home();
            }
        } catch (Throwable $error) {
            // Starter-only error handler. Students should avoid displaying
            // sensitive DB details in production and implement user-friendly errors.
            http_response_code(500);
            error_log($error->getMessage());
            echo 'Unable to complete the request. Check the application log.';
        }
    }

    /** WORKING EXAMPLE: include the homepage template. */
    private function home(): void
    {
        include __DIR__ . '/templates/home.php';
    }

    /** WORKING EXAMPLE: call a DB method and pass rows to a template. */
    private function viewPrescriptions(): void
    {
        $prescriptions = $this->db->getAllPrescriptions();
        include __DIR__ . '/templates/viewPrescription.php';
    }

    /** PARTIAL EXAMPLE: validation + routing provided; DB insert is student work. */
    private function addPrescription(): void
    {
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            include __DIR__ . '/templates/addPrescription.php';
            return;
        }

        $patientUserName = trim((string) ($_POST['patient_username'] ?? ''));
        $medicationId = filter_var($_POST['medication_id'] ?? null, FILTER_VALIDATE_INT);
        $quantity = filter_var($_POST['quantity'] ?? null, FILTER_VALIDATE_INT);
        $instructions = trim((string) ($_POST['dosage_instructions'] ?? ''));

        if ($patientUserName === '' || $medicationId === false || $medicationId < 1
            || $quantity === false || $quantity < 1) {
            http_response_code(400);
            echo 'Provide a patient username, valid medication ID, and positive quantity.';
            return;
        }

        // Complete PharmacyDatabase::addPrescription() so this works.
        try {
            $this->db->addPrescription($patientUserName, $medicationId, $instructions, $quantity);
            header('Location: index.php?action=viewPrescription');
            exit;
        }
        catch (InvalidArgumentException $e) {
            http_response_code(400);
            $errorMessage = $e->getMessage();
        }
        catch (mysqli_sql_exception $e) {
            http_response_code(500);
            error_log($e->getMessage());
            $errorMessage = 'Unable to create prescription.';
        }

        include __DIR__ . '/templates/addPrescription.php';

    }

    /** STUDENT TASK: finish each route and create the corresponding template. */
    private function viewInventory(): void
    {
        // Call medicationInventory() 
        $inventory = $this->db->medicationInventory();

        // and display inventory rows.
        include __DIR__ . '/templates/viewInventory.php';

    }

    private function addUser(): void
    {
        // Handle GET form
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            include __DIR__ . '/templates/addUser.php';
            return;
        }


        $userName = trim((string) ($_POST['user_name'] ?? ''));
        $contactInfo = trim((string) ($_POST['contact_info'] ?? ''));
        $userType = (string) ($_POST['user_type'] ?? '');

        // POST validation 
        if ($userName === '' || 
            ($userType !== 'patient' && $userType !== 'pharmacist')) {

            http_response_code(400);

            $errorMessage = 'Provide a username and valid user type.';

            include __DIR__ . '/templates/addUser.php';
            return;
        }
        

        // addUser() + redirect.
        try {
            $this->db->addUser(
                $userName,
                $contactInfo,
                $userType
            );

            header('Location: index.php?action=addUser&success=1');
            exit;
        }
        catch (InvalidArgumentException $e) {
            http_response_code(400);
            $errorMessage = $e->getMessage();
        }
        catch (mysqli_sql_exception $e) {
            http_response_code(500);
            error_log($e->getMessage());

            $errorMessage = 'Unable to create user.';
        }

        include __DIR__ . '/templates/addUser.php';

    }

    private function patientHistory(): void
    {
        // Validate patient ID,
        $prescriptions = [];

        if (!isset($_GET['patient_id'])) {
            include __DIR__ . '/templates/patientHistory.php';
            return;
        }

        $patientId = filter_var(
            $_GET['patient_id'],
            FILTER_VALIDATE_INT
        );

        if ($patientId === false || $patientId <= 0) {
            http_response_code(400);
            $errorMessage = 'Provide a valid patient ID.';

            include __DIR__ . '/templates/patientHistory.php';
            return;
        }

        // call getPatientPrescriptionHistory(),

        try {
            $prescriptions =
                $this->db->getPatientPrescriptionHistory($patientId);
        }
        catch (mysqli_sql_exception $e) {
            if ($e->getCode() === 1644) {
                http_response_code(400);
                $errorMessage = 'Patient does not exist.';
            }
            else {
                http_response_code(500);
                error_log($e->getMessage());
                $errorMessage = 'Unable to retrieve patient history.';
            }
        }

        // display results.

        include __DIR__ . '/templates/patientHistory.php';


    }

    private function lowStock(): void
    {
        // Validate threshold, call getLowStockMedications(), display results.
        
        $threshold = filter_var(
            $_GET['threshold'] ?? 10,
            FILTER_VALIDATE_INT
        );
        $medications = [];

        if ($threshold === false || $threshold < 0) {
            http_response_code(400);
            $errorMessage =  'Provide a threshold of zero or greater.';

            include __DIR__ . '/templates/lowStock.php';
            return;
        }

        try{
           $medications = $this->db->getLowStockMedications($threshold);
        }

        catch(mysqli_sql_exception $e){
            if($e->getCode() === 1644){
                    http_response_code(400);
                    $errorMessage = 'Invalid stock threshold.';
            }
            else{
                http_response_code(500);
                error_log($e->getMessage());
                $errorMessage = 'Unable to retrieve low-stock medications.';
            }
        }

        include __DIR__ . '/templates/lowStock.php';
        return;

    }

    private function processSale(): void
    {
        // Handle GET form + POST validation; call processSale().
        if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
            include __DIR__ . '/templates/processSale.php';
            return;
        }

        $prescriptionId = filter_var($_POST['prescription_id'] ?? null, FILTER_VALIDATE_INT);
        $quantitySold = filter_var($_POST['quantity_sold'] ?? null, FILTER_VALIDATE_INT);

        if ($prescriptionId === false || $prescriptionId < 1
            || $quantitySold === false || $quantitySold < 1) {
            http_response_code(400);
            $errorMessage =  'Provide a valid prescription ID and positive quantity sold.';

            include __DIR__ . '/templates/processSale.php';
            return;
        }

        // Complete PharmacyDatabase::processSale() so this works.
        try{
           $this->db->processSale($prescriptionId,$quantitySold);
            header('Location: index.php?action=processSale&success=1');
            exit; 
        }
        catch(mysqli_sql_exception $e){
            if($e->getCode() === 1644){
                    http_response_code(400);
                    $errorMessage = $e->getMessage();
            }
            else{
                http_response_code(500);
                error_log($e->getMessage());
                $errorMessage = 'Unable to process the sale.';
            }

            include __DIR__ . '/templates/processSale.php';
            return;
        }

        // Show success/failure and demonstrate insufficient-stock rollback.
    

    }
}

$portal = new PharmacyPortal();
$portal->handleRequest();
