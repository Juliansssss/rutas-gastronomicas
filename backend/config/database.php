
<?php

$host = 'db';
$dbname = 'rutas_gastronomicas';
$username = 'rutas_user';
$password = 'rutas_password';

try {

    $pdo = new PDO(
        "mysql:host=$host;dbname=$dbname;charset=utf8mb4",
        $username,
        $password
    );

    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);

} catch (PDOException $e) {

    die("Error de conexion: " . $e->getMessage());

}

?>
