USE pharmacy_portal_db;

--  ProcessSale procedure

DELIMITER $$

CREATE PROCEDURE ProcessSale(
    IN p_prescriptionId INT,
    IN p_quantitySold INT
)
BEGIN
    DECLARE v_medicationId INT DEFAULT NULL;
    DECLARE v_quantityAvailable INT DEFAULT NULL;
    DECLARE v_unitPrice DECIMAL(10,2) DEFAULT NULL;
    DECLARE v_saleAmount DECIMAL(10,2) DEFAULT NULL;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;


    IF p_prescriptionId IS NULL OR p_prescriptionId <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Prescription ID must be positive';
    END IF;

    IF p_quantitySold IS NULL OR p_quantitySold <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Quantity sold must be positive';
    END IF;

    START TRANSACTION;
    
    SELECT medicationId
    INTO v_medicationId
    FROM Prescriptions
    WHERE prescriptionId = p_prescriptionId;

    IF v_medicationId IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Prescription does not exist';
    END IF;

    SELECT quantityAvailable
    INTO v_quantityAvailable
    FROM Inventory
    WHERE medicationId = v_medicationId
    FOR UPDATE;

    SELECT unitPrice
    INTO v_unitPrice
    FROM Medications
    WHERE medicationId = v_medicationId;

    IF v_quantityAvailable IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Inventory record does not exist';
    END IF;

    IF p_quantitySold > v_quantityAvailable  THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Insufficient inventory';
    END IF;

    IF v_unitPrice IS NULL OR v_unitPrice <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid medication price';
    END IF;

    SET v_saleAmount = p_quantitySold * v_unitPrice;

    INSERT INTO Sales (prescriptionId, quantitySold, saleAmount)
    VALUES (
        p_prescriptionId,p_quantitySold,v_saleAmount
    );

    UPDATE Inventory
    SET quantityAvailable = quantityAvailable - p_quantitySold
    WHERE medicationId = v_medicationId;

    COMMIT;


END $$

DELIMITER ;


-- AddOrUpdateUser procedure

DELIMITER $$

CREATE PROCEDURE AddOrUpdateUser(
    IN p_userId INT,
    IN p_userName VARCHAR(45),
    IN p_contactInfo VARCHAR(255),
    IN p_userType VARCHAR(20)
)
BEGIN
    DECLARE v_duplicateCount INT DEFAULT 0;
    DECLARE v_userExists INT DEFAULT 0;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;


    IF p_userName IS NULL OR TRIM(p_userName) = '' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid username';
    END IF;

    IF p_userType IS NULL OR p_userType NOT IN ('patient', 'pharmacist') THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid user type inputted';
    END IF;

    START TRANSACTION;
    
    SELECT COUNT(*)
    INTO v_duplicateCount
    FROM Users
    WHERE userName = p_userName 
    AND (p_userId IS NULL OR userId <> p_userId);

    IF v_duplicateCount > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Username already exists';
    END IF;

    
    IF p_userId IS NULL THEN
        INSERT INTO Users (userName, contactInfo, userType)
        VALUES (
            p_userName,p_contactInfo,p_userType
        );
    
    ELSE
        SELECT COUNT(*)
        INTO v_userExists
        FROM Users
        WHERE userId = p_userId;

        IF v_userExists = 0 THEN
            SIGNAL SQLSTATE '45000'
                SET MESSAGE_TEXT = 'User does not exist';
        END IF;

        UPDATE Users
        SET userName= p_userName,
            contactInfo = p_contactInfo,
            userType = p_userType
        WHERE userId = p_userId;

    END IF;


    COMMIT;


END $$

DELIMITER ;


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


-- GetLowStockMedications procedure

DELIMITER $$

CREATE PROCEDURE GetLowStockMedications(
    IN p_threshold INT
)
BEGIN

    -- Parameter validation
    IF p_threshold IS NULL OR p_threshold < 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Stock threshold must be positive';
    END IF;

    -- SELECT query with JOIN
    SELECT m.medicationId,m.medicationName,m.dosage,m.manufacturer,m.unitPrice,
            i.quantityAvailable,i.lastUpdated
    FROM Medications AS m
    JOIN Inventory AS i ON m.medicationId = i.medicationId
    WHERE i.quantityAvailable <= p_threshold
    ORDER BY i.quantityAvailable ASC;

END $$

DELIMITER ;
