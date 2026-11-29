<?php
/**
 * CIS 344 — Pharmacy Portal 2.0 (STUDENT STARTER)
 * Database access layer. Complete the marked TODO methods.
 * Expected tables: Users, Medications, Prescriptions, Inventory, Sales.
 * Expected view: MedicationInventoryView.
 * Uses the schema from the project handout; no real patient information.
 */
class PharmacyDatabase
{
    private mysqli $connection;

    public function __construct()
    {
        // Set these environment variables, or replace the defaults locally.
        // Never commit real credentials to a public repository.
        $host = getenv('PHARMACY_DB_HOST') ?: 'localhost';
        $port = (int) (getenv('PHARMACY_DB_PORT') ?: 3306);
        $name = getenv('PHARMACY_DB_NAME') ?: 'pharmacy_portal_db';
        $user = getenv('PHARMACY_DB_USER') ?: 'root';
        $password = getenv('PHARMACY_DB_PASSWORD') ?: '';

        mysqli_report(MYSQLI_REPORT_ERROR | MYSQLI_REPORT_STRICT);
        $this->connection = new mysqli($host, $user, $password, $name, $port);
        $this->connection->set_charset('utf8mb4');
    }

    /** WORKING EXAMPLE: retrieve prescriptions and medication names with a JOIN. */
    public function getAllPrescriptions(): array
    {
        $sql = 'SELECT p.prescriptionId, p.userId, p.medicationId,
                       m.medicationName, p.prescribedDate,
                       p.dosageInstructions, p.quantity, p.refillCount
                FROM Prescriptions AS p
                INNER JOIN Medications AS m ON m.medicationId = p.medicationId
                ORDER BY p.prescribedDate DESC';
        return $this->connection->query($sql)->fetch_all(MYSQLI_ASSOC);
    }

    /** WORKING EXAMPLE: look up a patient safely using a prepared statement. */
    public function findPatientByUsername(string $userName): ?array
    {
        $stmt = $this->connection->prepare(
            "SELECT userId, userName, contactInfo, userType
             FROM Users WHERE userName = ? AND userType = 'patient'"
        );
        $stmt->bind_param('s', $userName);
        $stmt->execute();
        $row = $stmt->get_result()->fetch_assoc();
        $stmt->close();
        return $row ?: null;
    }

    /** STUDENT TASK 1: complete prescription creation. */
    public function addPrescription(
        string $patientUserName,
        int $medicationId,
        string $dosageInstructions,
        int $quantity
    ): int {
        //  Validate positive quantity and valid medication ID.
        if ($medicationId <= 0 || $quantity <= 0) {
            throw new InvalidArgumentException(
                "Medication ID and quantity must be positive."
            );
        }

        //  Use findPatientByUsername() to locate an existing patient.
        $patient = $this->findPatientByUsername($patientUserName);

        if ($patient === null) {
            throw new InvalidArgumentException(
                "Patient does not exist."
            );
        }

        $userId = $patient['userId'];

        //  Check that the medication exists.
        $stmt = $this->connection->prepare(
            "SELECT medicationId FROM Medications
            WHERE medicationId = ?"
        );

        try {
            $stmt->bind_param('i', $medicationId);
            $stmt->execute();

            $medication = $stmt->get_result()->fetch_assoc();

            if (!$medication) {
                throw new InvalidArgumentException(
                    "Medication does not exist."
                );
            }
        }
        finally {
            $stmt->close();
        }

        //  Insert using a prepared statement. Include prescribedDate
        //       (required by the original schema), e.g. NOW().
        $stmt = $this->connection->prepare(
            "INSERT INTO Prescriptions
            (userId, medicationId, prescribedDate,
            dosageInstructions, quantity, refillCount)
            VALUES (?, ?, NOW(), ?, ?, 0)"
        );


        //  Return the new prescriptionId. Throw a helpful exception on failure.
        try {
            $stmt->bind_param(
                'iisi',
                $userId,
                $medicationId,
                $dosageInstructions,
                $quantity
            );

            $stmt->execute();

            return $stmt->insert_id;
        }
        finally {
            $stmt->close();
        }

    }

    /** STUDENT TASK 2: add a user, validating the user type and duplicates. */
    public function addUser(string $userName, string $contactInfo, string $userType): int
    {
        //  Allow only 'patient' or 'pharmacist'.

        if ($userType !== 'patient' && $userType !== 'pharmacist') {
            throw new InvalidArgumentException(
                "Invalid user type."
            );
        }

        //  Reject blank usernames and handle duplicate usernames.

        $userName = trim($userName);

        if ($userName === '') {
            throw new InvalidArgumentException(
                "Username cannot be empty."
            );
        }

        //  Use a prepared INSERT 

        $stmt = $this->connection->prepare(
            "INSERT INTO Users (userName, contactInfo, userType)
            VALUES (?, ?, ?)"
        );

        // return the new userId.
        try {
            $stmt->bind_param(
                'sss', $userName, $contactInfo, $userType
            );

            $stmt->execute();

            return $stmt->insert_id;
        }
        catch (mysqli_sql_exception $e) {
            if ($e->getCode() === 1062) {
                throw new InvalidArgumentException(
                    "Username already exists."
                );
            }

            throw $e;
        }
        finally {
            $stmt->close();
        }


    }

    /** STUDENT TASK 3: query the required database view. */
    public function medicationInventory(): array
    {
        //  SELECT from MedicationInventoryView.
        $result = $this->connection->query(
            "SELECT * FROM MedicationInventoryView"
        );

        //  Return an array of associative rows.
        return $result->fetch_all(MYSQLI_ASSOC);

    }

    /** STUDENT TASK 4: patient-specific prescription history using JOINs. */
    public function getPatientPrescriptionHistory(int $patientId): array
    {
        //  Validate the patient ID.
        if($patientId <= 0){
            throw new InvalidArgumentException(
                "Patient ID must be positive"
            ); 
        }

        //  Query prescriptions for this patient with medication details.

        $stmt = $this->connection->prepare(
            "CALL GetPatientHistory(?)"
        );

        //  Use a prepared statement and order newest first.

        try{
            $stmt->bind_param('i', $patientId);
            $stmt->execute();
            $row = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
            return $row;
        }
        finally{
            $stmt->close();
        }
        
    }

    /** STUDENT TASK 5: low-stock report with a configurable threshold. */
    public function getLowStockMedications(int $threshold): array
    {
        //  Validate threshold >= 0.
        if($threshold < 0){
            throw new InvalidArgumentException(
                "Stock threshold cannot be positive"
            );
        } 
        //  Join Medications with Inventory and filter low stock.
        $stmt = $this->connection->prepare(
            "CALL GetLowStockMedications(?)"
        );

        try{
            $stmt->bind_param('i', $threshold);
            $stmt->execute();
            $row = $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
            return $row;
        }
        finally{
            $stmt->close();
        }
        
        
    }

    /** STUDENT TASK 6: call a transactional MySQL ProcessSale procedure. */
    public function processSale(int $prescriptionId, int $quantitySold): void
    {
        //  Validate inputs and CALL ProcessSale(?, ?).

        if($prescriptionId<= 0){
            throw new InvalidArgumentException(
                "Prescription ID must be positive"
            );
        } 

        if ($quantitySold <= 0) {
            throw new InvalidArgumentException(
                "Quantity sold must be positive"
            );
        }

        $stmt = $this->connection->prepare(
            "CALL ProcessSale(?,?)"
        );

        try{
            $stmt->bind_param('ii', $prescriptionId, $quantitySold);
            $stmt->execute();
        }
        finally{
            $stmt->close();
        }
        

        // The stored procedure must atomically record the sale and decrement
        // inventory; insufficient stock must leave both tables unchanged.
    }
}
