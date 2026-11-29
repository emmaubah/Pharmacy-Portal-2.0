-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Nov 28, 2026 at 07:50 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET FOREIGN_KEY_CHECKS=0;
SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `pharmacy_portal_db`
--
CREATE DATABASE IF NOT EXISTS `pharmacy_portal_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci;
USE `pharmacy_portal_db`;

DELIMITER $$
--
-- Procedures
--
CREATE DEFINER=`root`@`localhost` PROCEDURE `AddOrUpdateUser` (IN `p_userId` INT, IN `p_userName` VARCHAR(45), IN `p_contactInfo` VARCHAR(255), IN `p_userType` VARCHAR(20))   BEGIN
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


END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `GetLowStockMedications` (IN `p_threshold` INT)   BEGIN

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

END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `GetPatientHistory` (IN `p_userId` INT)   BEGIN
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


END$$

CREATE DEFINER=`root`@`localhost` PROCEDURE `ProcessSale` (IN `p_prescriptionId` INT, IN `p_quantitySold` INT)   BEGIN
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
            SET MESSAGE_TEXT = 'Prescription ID must be postive';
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
    

END$$

DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `inventory`
--

CREATE TABLE `inventory` (
  `inventoryId` int(11) NOT NULL,
  `medicationId` int(11) NOT NULL,
  `quantityAvailable` int(11) NOT NULL CHECK (`quantityAvailable` >= 0),
  `lastUpdated` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `inventory`
--

INSERT INTO `inventory` (`inventoryId`, `medicationId`, `quantityAvailable`, `lastUpdated`) VALUES
(1, 1, 34, '2026-11-28 01:31:14'),
(2, 2, 74, '2026-11-27 18:41:54'),
(3, 3, 3, '2026-11-25 05:46:55');

--
-- Triggers `inventory`
--
DELIMITER $$
CREATE TRIGGER `PreventNegativeInventoryInsert` BEFORE INSERT ON `inventory` FOR EACH ROW BEGIN
    IF NEW.quantityAvailable < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Inventory quantity cannot be negative.';
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `PreventNegativeInventoryUpdate` BEFORE UPDATE ON `inventory` FOR EACH ROW BEGIN
    IF NEW.quantityAvailable < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT =
            'Inventory quantity cannot be negative.';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Stand-in structure for view `medicationinventoryview`
-- (See below for the actual view)
--
CREATE TABLE `medicationinventoryview` (
`medicationId` int(11)
,`medicationName` varchar(100)
,`dosage` varchar(50)
,`manufacturer` varchar(100)
,`quantityAvailable` int(11)
);

-- --------------------------------------------------------

--
-- Table structure for table `medications`
--

CREATE TABLE `medications` (
  `medicationId` int(11) NOT NULL,
  `medicationName` varchar(100) NOT NULL,
  `dosage` varchar(50) NOT NULL,
  `manufacturer` varchar(100) NOT NULL,
  `unitPrice` decimal(10,2) NOT NULL DEFAULT 0.00 CHECK (`unitPrice` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `medications`
--

INSERT INTO `medications` (`medicationId`, `medicationName`, `dosage`, `manufacturer`, `unitPrice`) VALUES
(1, 'DemoMed A', '500 mg', 'Sample Pharma', 2.50),
(2, 'DemoMed B', '250 mg', 'Demo Labs', 4.00),
(3, 'DemoMed C', '10 mg', 'Fictional Healthcare', 1.25);

-- --------------------------------------------------------

--
-- Stand-in structure for view `patientprescriptionsummaryview`
-- (See below for the actual view)
--
CREATE TABLE `patientprescriptionsummaryview` (
`userName` varchar(45)
,`medicationName` varchar(100)
,`prescribedDate` datetime
,`quantity` int(11)
,`refillCount` int(11)
);

-- --------------------------------------------------------

--
-- Table structure for table `prescriptions`
--

CREATE TABLE `prescriptions` (
  `prescriptionId` int(11) NOT NULL,
  `userId` int(11) NOT NULL,
  `medicationId` int(11) NOT NULL,
  `prescribedDate` datetime NOT NULL,
  `dosageInstructions` varchar(200) NOT NULL,
  `quantity` int(11) NOT NULL CHECK (`quantity` > 0),
  `refillCount` int(11) NOT NULL DEFAULT 0 CHECK (`refillCount` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `prescriptions`
--

INSERT INTO `prescriptions` (`prescriptionId`, `userId`, `medicationId`, `prescribedDate`, `dosageInstructions`, `quantity`, `refillCount`) VALUES
(1, 1, 1, '2026-11-10 09:30:00', 'Take one tablet daily', 30, 0),
(2, 2, 2, '2026-11-15 11:00:00', 'Take one tablet twice daily', 60, 2),
(3, 1, 3, '2026-11-20 14:30:00', 'Take one tablet with food', 15, 1),
(4, 5, 1, '2026-11-27 22:58:34', 'Take one tablet daily', 20, 0),
(5, 8, 1, '2026-11-28 01:24:03', 'Take one tablet daily', 10, 0);

-- --------------------------------------------------------

--
-- Table structure for table `sales`
--

CREATE TABLE `sales` (
  `saleId` int(11) NOT NULL,
  `prescriptionId` int(11) NOT NULL,
  `saleDate` datetime NOT NULL DEFAULT current_timestamp(),
  `quantitySold` int(11) NOT NULL CHECK (`quantitySold` > 0),
  `saleAmount` decimal(10,2) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `sales`
--

INSERT INTO `sales` (`saleId`, `prescriptionId`, `saleDate`, `quantitySold`, `saleAmount`) VALUES
(1, 1, '2026-11-25 05:26:33', 10, 25.00),
(2, 2, '2026-11-25 05:45:03', 5, 20.00),
(3, 3, '2026-11-25 05:46:55', 2, 2.50),
(4, 1, '2026-11-27 18:20:47', 1, 2.50),
(5, 2, '2026-11-27 18:41:54', 1, 4.00),
(6, 5, '2026-11-28 01:31:14', 5, 12.50);

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `userId` int(11) NOT NULL,
  `userName` varchar(45) NOT NULL,
  `contactInfo` varchar(255) DEFAULT NULL,
  `userType` enum('patient','pharmacist') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`userId`, `userName`, `contactInfo`, `userType`) VALUES
(1, 'patient_maya', 'maya@example.test', 'patient'),
(2, 'patient_david', 'david@example.test', 'patient'),
(3, 'pharmacist_lee', 'lee@example.test', 'pharmacist'),
(4, 'patient_sara', 'sara_updated@example.test', 'patient'),
(5, 'test_patient_01', 'patient01@example.com', 'patient'),
(6, 'test_pharmacist_01', 'pharmacist01@example.com', 'pharmacist'),
(8, 'integration_patient', 'integration@example.test', 'patient');

-- --------------------------------------------------------

--
-- Structure for view `medicationinventoryview`
--
DROP TABLE IF EXISTS `medicationinventoryview`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `medicationinventoryview`  AS SELECT `m`.`medicationId` AS `medicationId`, `m`.`medicationName` AS `medicationName`, `m`.`dosage` AS `dosage`, `m`.`manufacturer` AS `manufacturer`, `i`.`quantityAvailable` AS `quantityAvailable` FROM (`medications` `m` join `inventory` `i` on(`m`.`medicationId` = `i`.`medicationId`)) ;

-- --------------------------------------------------------

--
-- Structure for view `patientprescriptionsummaryview`
--
DROP TABLE IF EXISTS `patientprescriptionsummaryview`;

CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `patientprescriptionsummaryview`  AS SELECT `u`.`userName` AS `userName`, `m`.`medicationName` AS `medicationName`, `p`.`prescribedDate` AS `prescribedDate`, `p`.`quantity` AS `quantity`, `p`.`refillCount` AS `refillCount` FROM ((`prescriptions` `p` join `users` `u` on(`p`.`userId` = `u`.`userId`)) join `medications` `m` on(`p`.`medicationId` = `m`.`medicationId`)) WHERE `u`.`userType` = 'patient' ;

--
-- Indexes for dumped tables
--

--
-- Indexes for table `inventory`
--
ALTER TABLE `inventory`
  ADD PRIMARY KEY (`inventoryId`),
  ADD UNIQUE KEY `medicationId` (`medicationId`);

--
-- Indexes for table `medications`
--
ALTER TABLE `medications`
  ADD PRIMARY KEY (`medicationId`);

--
-- Indexes for table `prescriptions`
--
ALTER TABLE `prescriptions`
  ADD PRIMARY KEY (`prescriptionId`),
  ADD KEY `userId` (`userId`),
  ADD KEY `medicationId` (`medicationId`);

--
-- Indexes for table `sales`
--
ALTER TABLE `sales`
  ADD PRIMARY KEY (`saleId`),
  ADD KEY `prescriptionId` (`prescriptionId`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`userId`),
  ADD UNIQUE KEY `userName` (`userName`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `inventory`
--
ALTER TABLE `inventory`
  MODIFY `inventoryId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `medications`
--
ALTER TABLE `medications`
  MODIFY `medicationId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `prescriptions`
--
ALTER TABLE `prescriptions`
  MODIFY `prescriptionId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `sales`
--
ALTER TABLE `sales`
  MODIFY `saleId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `userId` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `inventory`
--
ALTER TABLE `inventory`
  ADD CONSTRAINT `inventory_ibfk_1` FOREIGN KEY (`medicationId`) REFERENCES `medications` (`medicationId`);

--
-- Constraints for table `prescriptions`
--
ALTER TABLE `prescriptions`
  ADD CONSTRAINT `prescriptions_ibfk_1` FOREIGN KEY (`userId`) REFERENCES `users` (`userId`),
  ADD CONSTRAINT `prescriptions_ibfk_2` FOREIGN KEY (`medicationId`) REFERENCES `medications` (`medicationId`);

--
-- Constraints for table `sales`
--
ALTER TABLE `sales`
  ADD CONSTRAINT `sales_ibfk_1` FOREIGN KEY (`prescriptionId`) REFERENCES `prescriptions` (`prescriptionId`);
SET FOREIGN_KEY_CHECKS=1;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
