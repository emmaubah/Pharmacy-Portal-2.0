USE pharmacy_portal_db;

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