# CIS 344 — Pharmacy Portal 2.0 (Fall 2026)

Lehman College | Database Design and Programming

## Project overview

Pharmacy Portal 2.0 is a web application built using PHP, HTML, and MySQL. It was developed from the starter files provided for CIS 344. The portal allows users to add patients and pharmacists, create and view prescriptions, search patient history, check medication inventory, identify low-stock medications, and process sales.

The project demonstrates database relationships, prepared statements, input validation, stored procedures, views, triggers, and transactions. All records used in the application are fictional. This is a classroom prototype, not a system intended for real patient care.

## 1. Requirements

- XAMPP with Apache, PHP 8 or later, and MySQL
- phpMyAdmin
- A web browser and a code editor, such as Visual Studio Code
- Git and a GitHub account for repository submission

### Development environment

| Component | Version or setting |
| --- | --- |
| Operating system | Windows |
| XAMPP | Installed package version to be confirmed |
| PHP | 8.2.12 |
| phpMyAdmin | 5.2.1 |
| Apache | Default HTTP port 80, as used in the localhost URL |
| Database port | Starter default: 3306; actual port to be confirmed |

The PHP and phpMyAdmin versions are recorded in `pharmacy_portal_db_final.sql`.

## 2. Installation and setup (Windows)

1. Download or extract the project and name the folder `PharmacyPortal2`.
2. Move the folder to `C:\xampp\htdocs\PharmacyPortal2\`. Make sure `index.php`, both PHP classes, and the `templates` folder are directly inside it.
3. Open the XAMPP Control Panel and start Apache and MySQL.
4. Open [phpMyAdmin](http://localhost/phpmyadmin/) in a browser.
5. Set up the database using **one** of the following options.

   **Option A: Individual SQL scripts**

   Create and select a database named `pharmacy_portal_db`. Import the following scripts in order:

   1. `schema.sql`
   2. `seed.sql`
   3. `procedures.sql`
   4. `views.sql`
   5. `triggers.sql`

   **Option B: Final SQL export**

   On a clean local database server, import `pharmacy_portal_db_final.sql` through phpMyAdmin. The export contains the database creation statement, tables, fictional records, procedures, views, and triggers. The export has been inspected, but a separate restoration test was not performed. Its database object definers may need to be adjusted for a different database account.

   Do not import both options into the same populated database. Back up an existing database before making changes.

6. Review the connection settings in `PharmacyDatabase.php` and adjust them to match the local installation if needed.
7. Open [Pharmacy Portal 2.0](http://localhost/PharmacyPortal2/) in a browser.
8. Use the homepage links to access the application features.

If Apache uses a different port, include it in the URL. PHP files must be served through Apache, not opened directly using `file://`.

## 3. Database configuration

The starter database class uses the following environment variables and default settings:

| Variable | Default |
| --- | --- |
| `PHARMACY_DB_HOST` | `localhost` |
| `PHARMACY_DB_PORT` | `3306` |
| `PHARMACY_DB_NAME` | `pharmacy_portal_db` |
| `PHARMACY_DB_USER` | `root` |
| `PHARMACY_DB_PASSWORD` | Empty string |

These defaults are intended for local classroom use only. Use the settings for your own database installation. Do not publish actual database credentials or real patient information. The application uses `mysqli` for database access.

## 4. Project structure

```text
PharmacyPortal2/
├── index.php
├── PharmacyDatabase.php
├── PharmacyServer.php
├── README.md
├── schema.sql
├── seed.sql
├── procedures.sql
├── views.sql
├── triggers.sql
├── pharmacy_portal_db_final.sql
├── add_or_update_user_test.sql
├── get_patient_history_test.sql
├── get_low_stock_medications_test.sql
└── templates/
    ├── home.php
    ├── addPrescription.php
    ├── viewPrescription.php
    ├── addUser.php
    ├── viewInventory.php
    ├── patientHistory.php
    ├── lowStock.php
    └── processSale.php
```

- `index.php`: Application entry point.
- `PharmacyDatabase.php`: Database connection, queries, and database methods.
- `PharmacyServer.php`: Request routing, validation, and page selection.
- `templates/`: Forms, tables, and messages displayed in the browser.
- SQL scripts: Database structure, sample records, procedures, views, triggers, and separate procedure tests.
- `pharmacy_portal_db_final.sql`: Export of the database after integration testing.

## 5. Database design

### Tables

| Table | Primary key | Purpose |
| --- | --- | --- |
| `Users` | `userId` | Stores usernames, contact information, and user roles. |
| `Medications` | `medicationId` | Stores medication details and unit prices. |
| `Prescriptions` | `prescriptionId` | Connects patients to medications and stores prescription details. |
| `Inventory` | `inventoryId` | Tracks medication quantities and the last update date. |
| `Sales` | `saleId` | Records prescription sales, quantities, dates, and amounts. |

Foreign keys connect prescriptions to users and medications, inventory to medications, and sales to prescriptions. Usernames and inventory medication IDs are unique. The schema also includes checks for positive prescription and sale quantities and nonnegative inventory, refill counts, and medication prices. All five tables use InnoDB.

### Stored procedures

| Procedure and parameters | Purpose |
| --- | --- |
| `AddOrUpdateUser(userId, userName, contactInfo, userType)` | Inserts a user when the ID is `NULL` or updates an existing user. Checks usernames and roles. |
| `GetPatientHistory(userId)` | Returns the selected patient's prescriptions, newest first. |
| `GetLowStockMedications(threshold)` | Returns medications with available quantities less than or equal to the threshold. |
| `ProcessSale(prescriptionId, quantitySold)` | Checks the prescription, quantity, price, and inventory before recording a sale and reducing stock. |

`ProcessSale` uses a transaction and locks the inventory row while checking stock. It commits the sale and stock update together or rolls back if an SQL exception occurs.

The sale amount is calculated as:

```text
saleAmount = quantitySold × unitPrice
```

For example, selling 5 units of DemoMed A at $2.50 per unit produces a sale amount of $12.50. Creating a prescription does not reduce inventory; stock is deducted when a sale is processed.

### Views

- `MedicationInventoryView`: Displays medication IDs, names, dosages, manufacturers, and available quantities. The inventory page retrieves data from this view.
- `PatientPrescriptionSummaryView`: Displays patient usernames, medication names, prescription dates, quantities, and refill counts using joins.

### Triggers

- `PreventNegativeInventoryInsert`: Rejects new inventory records with negative quantities.
- `PreventNegativeInventoryUpdate`: Rejects updates that would set inventory to a negative quantity.

## 6. Application features

| Student task | Database method | Functionality |
| --- | --- | --- |
| 1 | `addPrescription()` | Checks the patient, medication, and positive quantity before inserting a prescription using a prepared statement. |
| 2 | `addUser()` | Validates usernames and patient/pharmacist roles, rejects duplicates, and uses a prepared INSERT. |
| 3 | `medicationInventory()` | Queries `MedicationInventoryView` and returns associative rows. |
| 4 | `getPatientPrescriptionHistory()` | Retrieves prescription history for a selected patient. |
| 5 | `getLowStockMedications()` | Retrieves medications based on the supplied stock threshold. |
| 6 | `processSale()` | Calls the transactional `ProcessSale` procedure and handles sale results. |

The existing prescription listing and patient lookup examples were retained. The Add User page uses a prepared INSERT; `AddOrUpdateUser` is a separate stored procedure available for direct SQL use. The controller actions and corresponding templates connect the database methods to the application.

### Using the portal

| Page | Instructions |
| --- | --- |
| Add User | Enter a username, contact information, and patient or pharmacist role. |
| Add Prescription | Enter an existing patient username, medication ID, dosage instructions, and positive quantity. |
| View Prescriptions | Review the stored prescriptions and medication names. |
| View Inventory | Check the current medication quantities. |
| Patient History | Enter a patient ID to view that patient's prescriptions. |
| Low Stock | Enter a nonnegative stock threshold. |
| Process Sale | Enter an existing prescription ID and the quantity sold. |

## 7. Testing results

Testing was performed locally using the browser, phpMyAdmin, and the PHP command-line syntax checker. The following results were recorded during development.

| Test | Observed result |
| --- | --- |
| PHP syntax | All 11 PHP files passed the syntax check. |
| Add User | Test patient and pharmacist records were created and verified in `Users`. |
| User validation | A duplicate username was rejected, and the missing/invalid input validation message was displayed. |
| Add Prescription | Prescription ID 4 was created for patient ID 5 and verified in the database. |
| Prescription validation | Unknown patient and medication IDs were rejected; blank required fields and negative quantities were blocked by browser validation. |
| View Inventory | All three demonstration medications were displayed with their stock quantities. |
| Patient History | Patient ID 8 returned prescription ID 5 in the browser and through `CALL GetPatientHistory(8)`. |
| Low Stock | Threshold 10 returned DemoMed C with 3 units available in the browser and through `CALL GetLowStockMedications(10)`. |
| Second view | `PatientPrescriptionSummaryView` returned four prescription records when first tested. |
| Negative inventory | An update to -10 was rejected with error 1644; the existing quantity remained 39. |
| Successful sale | Sale ID 6 recorded 5 units for prescription ID 5, totaling $12.50. |
| Inventory update | DemoMed A decreased from 39 to 34 units after the successful sale. |
| Insufficient stock | The sale was rejected. Inventory stayed at 34 units, and no additional sale appeared for prescription ID 5. |
| Database objects | Five base tables, four stored procedures, two views, and two triggers were confirmed. |

### End-to-end integration test

A fictional patient named `integration_patient` was created with user ID 8. A prescription for 10 units of DemoMed A was then created with prescription ID 5. The prescription appeared in the patient's history, and inventory remained at 39 units until a sale was processed.

A sale of 5 units was processed successfully and recorded as sale ID 6. The inventory decreased to 34 units, and the sale total was $12.50. A later attempt to sell more than the available stock was rejected without changing the inventory or adding another sale for that prescription.

Screenshots were collected for the final project report. A separate database restoration test and a direct negative-inventory INSERT test are not claimed as completed here.

## 8. Submission

The course requires a public GitHub repository containing the completed PHP files, templates, SQL scripts, README, and PDF report. The report must include the ER diagram, schema and constraints, explanations of the PHP methods and SQL objects, transaction design, screenshots, test cases, challenges, and conclusions.

Submit the GitHub repository URL through Blackboard and prepare to demonstrate a successful sale, a failed sale, and the database transaction and integrity features. Follow the instructor's final project handout for the submission and presentation requirements.

## Troubleshooting

- **404 Not Found:** Check the project folder name, its location under `htdocs`, and the browser URL.
- **Apache or MySQL will not start:** Check for port conflicts or configuration errors in XAMPP.
- **Database connection failed:** Confirm the database service is running and the connection settings are correct.
- **Table, view, or procedure not found:** Confirm that the required SQL scripts were imported into `pharmacy_portal_db`.
- **Blank page or HTTP 500:** Check the Apache/PHP error logs and run the PHP syntax checker.
- **Insufficient inventory:** Check the available stock before processing a sale.
