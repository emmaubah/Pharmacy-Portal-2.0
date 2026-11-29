USE pharmacy_portal_db;

-- GetPatientHistory procedure

DELIMITER $$

CREATE PROCEDURE GetPatientHistory(
    IN p_userId INT
)
BEGIN
    DECLARE v_userExists INT DEFAULT 0;

    -- Validation logic goes here
    IF p_userId IS NULL OR p_userId <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Patient ID must be positive';
    END IF;

    -- SELECT query with JOINs goes here
    SELECT COUNT(*)
    INTO v_userExists
    FROM Users
    WHERE userId = p_userId 
        AND userType = 'patient';

    IF v_userExists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Patient does not exist';
    END IF;

    SELECT p.prescriptionId,p.prescribedDate,p.dosageInstructions,p.quantity,
            p.refillCount,m.medicationName,m.dosage,u.userName
    FROM Users AS u
    JOIN Prescriptions AS p ON u.userId = p.userId
    JOIN Medications AS m ON p.medicationId = m.medicationId
    WHERE u.userId = p_userId
    ORDER BY p.prescribedDate DESC;


END $$

DELIMITER ;