USE pharmacy_portal_db;

INSERT INTO Users (userName, contactInfo, userType)
VALUES
    ('patient_maya', 'maya@example.test', 'patient'),
    ('patient_david', 'david@example.test', 'patient'),
    ('pharmacist_lee', 'lee@example.test', 'pharmacist');


INSERT INTO Medications (medicationName, dosage, manufacturer, unitPrice)
VALUES
    ('DemoMed A', '500 mg', 'Sample Pharma', 2.50),
    ('DemoMed B', '250 mg', 'Demo Labs', 4.00),
    ('DemoMed C', '10 mg', 'Fictional Healthcare', 1.25);


INSERT INTO Prescriptions
    (userId, medicationId, prescribedDate, dosageInstructions, quantity, refillCount)
VALUES
    (1, 1, '2026-11-10 09:30:00', 'Take one tablet daily', 30, 0),
    (2, 2, '2026-11-15 11:00:00', 'Take one tablet twice daily', 60, 2),
    (1, 3, '2026-11-20 14:30:00', 'Take one tablet with food', 15, 1);


INSERT INTO Inventory (medicationId, quantityAvailable)
VALUES
    (1, 50),
    (2, 80),
    (3, 5);

