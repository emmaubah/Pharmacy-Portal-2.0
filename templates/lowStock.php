<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>Low Stock | Pharmacy Portal 2.0</title>
</head>

<body>
    <header>
        <h1>Low Stock</h1>
        <nav><a href="index.php">Home</a> | <a href="index.php?action=addPrescription">Add Prescription</a> | <a
                href="index.php?action=viewPrescription">View Prescriptions</a> | <a
                href="index.php?action=viewInventory">Inventory</a></nav>
    </header>
    <main>

        <?php if (isset($errorMessage)): ?>

            <p style="color: red;">
                <?= htmlspecialchars($errorMessage) ?>
            </p>

        <?php elseif (empty($medications)): ?>

            <p>No low-stock medications found.</p>

        <?php else: ?>

            <table border="1" cellpadding="6">
                <thead>
                    <tr>
                        <th>Medication ID</th>
                        <th>Medication Name</th>
                        <th>Dosage</th>
                        <th>Manufacturer</th>
                        <th>Unit Price</th>
                        <th>Quantity Available</th>
                        <th>Last Updated</th>
                    </tr>
                </thead>
                <tbody>
                    <?php foreach ($medications as $m): ?>
                        <tr>
                            <td><?= htmlspecialchars((string) $m['medicationId']) ?></td>
                            <td><?= htmlspecialchars((string) $m['medicationName']) ?></td>
                            <td><?= htmlspecialchars((string) $m['dosage']) ?></td>
                            <td><?= htmlspecialchars((string) $m['manufacturer']) ?></td>
                            <td><?= htmlspecialchars((string) $m['unitPrice']) ?></td>
                            <td><?= htmlspecialchars((string) $m['quantityAvailable']) ?></td>
                            <td><?= htmlspecialchars((string) $m['lastUpdated']) ?></td>

                        </tr>
                    <?php endforeach; ?>

                </tbody>
            </table>


        <?php endif; ?>


        <form method="get" action="index.php"><input type="hidden" name="action" value="lowStock">
            <label>Threshold <input type="number" name="threshold" min="0" value="<?= htmlspecialchars((string) $threshold) ?>" required></label><button
                type="submit">Show</button>
        </form>
        <!-- <p>Display results from getLowStockMedications().</p> -->
    </main>
</body>

</html>