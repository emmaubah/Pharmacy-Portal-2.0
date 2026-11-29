USE pharmacy_portal_db;

-- Medication Inventory View

CREATE VIEW MedicationInventoryView AS
SELECT
    m.medicationId,
    m.medicationName,
    m.dosage,
    m.manufacturer,
    i.quantityAvailable
FROM Medications AS m
JOIN Inventory AS i
    ON m.medicationId = i.medicationId;


-- Patient Prescription Summary View

CREATE VIEW PatientPrescriptionSummaryView AS
SELECT
    u.userName,
    m.medicationName,
    p.prescribedDate,
    p.quantity,
    p.refillCount
FROM Prescriptions AS p
JOIN Users AS u
    ON p.userId = u.userId
JOIN Medications AS m
    ON p.medicationId = m.medicationId
WHERE u.userType = 'patient';
