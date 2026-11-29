USE pharmacy_portal_db;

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