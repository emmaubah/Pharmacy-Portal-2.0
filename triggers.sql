USE pharmacy_portal_db;

DELIMITER $$

-- Prevent negative inventory during insertion
CREATE TRIGGER PreventNegativeInventoryInsert
BEFORE INSERT ON Inventory
FOR EACH ROW
BEGIN
    IF NEW.quantityAvailable < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Inventory quantity cannot be negative.';
    END IF;
END$$

-- Prevent negative inventory during updates
CREATE TRIGGER PreventNegativeInventoryUpdate
BEFORE UPDATE ON Inventory
FOR EACH ROW
BEGIN
    IF NEW.quantityAvailable < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Inventory quantity cannot be negative.';
    END IF;
END$$

DELIMITER ;
