<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>Patient History | Pharmacy Portal 2.0</title>
</head>

<body>
    <header>
        <h1>Patient History</h1>
        <nav><a href="index.php">Home</a> | <a href="index.php?action=addPrescription">Add Prescription</a> | <a
                href="index.php?action=viewPrescription">View Prescriptions</a> | <a
                href="index.php?action=viewInventory">Inventory</a></nav>
    </header>
    <main>

        <form method="get" action="index.php"><input type="hidden" name="action" value="patientHistory">
            <label>Patient ID <input type="number" name="patient_id" min="1" required></label><button
                type="submit">Search</button>
        </form>

        <?php if (isset($errorMessage)): ?>

            <p style="color: red;">
                <?= htmlspecialchars($errorMessage) ?>
            </p>

        <?php elseif (isset($patientId)): ?>

            <?php if (empty($prescriptions)): ?>

                <p>No prescription history found.</p>

            <?php else: ?>

                <table border="1" cellpadding="6">
                    <thead>
                        <tr>
                            <th>Prescription ID</th>
                            <th>Prescribed Date</th>
                            <th>Dosage Instructions</th>
                            <th>Quantity</th>
                            <th>Refill Count</th>
                            <th>Medication Name</th>
                            <th>Dosage</th>
                            <th>Username</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($prescriptions as $p): ?>
                            <tr>
                                <td><?= htmlspecialchars((string) $p['prescriptionId']) ?></td>
                                <td><?= htmlspecialchars((string) $p['prescribedDate']) ?></td>
                                <td><?= htmlspecialchars((string) $p['dosageInstructions']) ?></td>
                                <td><?= htmlspecialchars((string) $p['quantity']) ?></td>
                                <td><?= htmlspecialchars((string) $p['refillCount']) ?></td>
                                <td><?= htmlspecialchars((string) $p['medicationName']) ?></td>
                                <td><?= htmlspecialchars((string) $p['dosage']) ?></td>
                                <td><?= htmlspecialchars((string) $p['userName']) ?></td>
                            </tr>
                        <?php endforeach; ?>

                    </tbody>
                </table>

                    <?php endif; ?>

                <?php endif; ?>



        


    </main>
</body>

</html>