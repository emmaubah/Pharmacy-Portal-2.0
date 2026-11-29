<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="utf-8">
    <meta name="viewport" content="width=device-width,initial-scale=1">
    <title>Process Sale | Pharmacy Portal 2.0</title>
</head>

<body>
    <header>
        <h1>Process Sale</h1>
        <nav><a href="index.php">Home</a> | <a href="index.php?action=addPrescription">Add Prescription</a> | <a
                href="index.php?action=viewPrescription">View Prescriptions</a> | <a
                href="index.php?action=viewInventory">Inventory</a></nav>
    </header>
    <main>
        <?php if (isset($errorMessage)): ?>

            <p style="color: red;">
                <?= htmlspecialchars($errorMessage) ?>
            </p>

        <?php elseif (isset($_GET['success']) 
            && $_GET['success'] === '1'): ?>

            <p style="color: green;">
                Sale processed successfully.
            </p>

        <?php endif; ?>


        <form method="post" action="index.php?action=processSale">
            <label>Prescription ID <input type="number" name="prescription_id" min="1" required></label>
            <p></p>
            <label>Quantity sold <input type="number" name="quantity_sold" min="1" required></label>
            <p></p>
            <button type="submit">Process Sale</button>
        </form>
        <!-- <p>Validate, invoke ProcessSale stored procedure, and show success or rollback errors safely.</p> -->
    </main>
</body>

</html>