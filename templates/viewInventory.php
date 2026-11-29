<!DOCTYPE html>
<html lang="en">
    <head>
        <meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
        <title>Medication Inventory | Pharmacy Portal 2.0</title>
    </head>
<body>
    <header><h1>Medication Inventory</h1>
        <nav>
            <a href="index.php">Home</a> 
            | <a href="index.php?action=addPrescription">Add Prescription</a> 
            | <a href="index.php?action=viewPrescription">View Prescriptions</a> 
            | <a href="index.php?action=viewInventory">Inventory</a>
        </nav>
    </header>
    <main>
        <table border="1" cellpadding="6">
            <thead>
                <tr>
                    <th>Medication ID</th>
                    <th>Medication Name</th>
                    <th>Dosage</th>
                    <th>Manufacturer</th>
                    <th>Quantity Available</th>
                </tr>
            </thead>

            <tbody>
                <?php foreach ($inventory as $m): ?>
                    <tr>
                        <td><?= htmlspecialchars((string) $m['medicationId']) ?></td>
                        <td><?= htmlspecialchars((string) $m['medicationName']) ?></td>
                        <td><?= htmlspecialchars((string) $m['dosage']) ?></td>
                        <td><?= htmlspecialchars((string) $m['manufacturer']) ?></td>
                        <td><?= htmlspecialchars((string) $m['quantityAvailable']) ?></td>
                    </tr>
                <?php endforeach; ?>
            </tbody>
        </table>

    </main>
</body>
</html>
