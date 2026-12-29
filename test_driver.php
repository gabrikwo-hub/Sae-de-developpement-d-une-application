<?php
// test_driver.php
$drivers = PDO::getAvailableDrivers();
echo "Available PDO drivers: " . implode(", ", $drivers) . "\n";

if (in_array('pgsql', $drivers)) {
    echo "✅ SUCCESS: pgsql driver is loaded and ready!\n";
} else {
    echo "❌ ERROR: pgsql driver is NOT loaded.\n";
}
?>