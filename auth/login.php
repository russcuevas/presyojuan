<?php
session_start();
$host = "localhost";
$user = "root";
$pass = "";
$db   = "presyojuan";

$error = "";

if ($_SERVER["REQUEST_METHOD"] == "POST") {
    $conn = new mysqli($host, $user, $pass, $db);

    $username = $conn->real_escape_string($_POST['username']);
    $password = $_POST['password']; // In a real app, use password_verify

    $result = $conn->query("SELECT * FROM users WHERE username='$username' AND password='$password'");

    if ($result->num_rows > 0) {
        $user_data = $result->fetch_assoc();
        $_SESSION['user_id'] = $user_data['user_id'];
        $_SESSION['username'] = $user_data['username'];
        $_SESSION['role'] = $user_data['role'];

        // Redirect based on role
        header("Location: ../index.html");
        exit();
    } else {
        $error = "Invalid username or password!";
    }
    $conn->close();
}
?>
<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <title>PresyoJuan — Login</title>
    <link rel="stylesheet" href="../style.css">
    <style>
        .login-container {
            max-width: 400px;
            margin: 100px auto;
            padding: 2rem;
        }

        .form-group {
            margin-bottom: 1rem;
        }

        .form-group label {
            display: block;
            margin-bottom: 0.5rem;
            color: var(--text-secondary);
        }

        .form-group input {
            width: 100%;
            padding: 0.8rem;
            background: var(--bg-card);
            border: 1px solid var(--border);
            color: var(--text-main);
            border-radius: 8px;
        }
    </style>
</head>

<body>
    <div class="card login-container">
        <div class="card-header" style="text-align:center; display:flex; flex-direction:column; align-items:center;">
            <img src="../presyojuan_logo_v8.svg" alt="PresyoJuan Logo" style="height:80px; margin-bottom:0.5rem;">
            <h1 class="gradient-text" style="font-size:1.6rem; margin:0;">PresyoJuan Login</h1>
        </div>
        <form method="POST">
            <?php if ($error): ?>
                <div style="color: var(--accent); margin-bottom: 1rem; text-align:center; font-weight:600;"><?php echo $error; ?></div>
            <?php endif; ?>
            <div class="form-group">
                <label>Username</label>
                <input type="text" name="username" required placeholder="Username here">
            </div>
            <div class="form-group">
                <label>Password</label>
                <input type="password" name="password" required placeholder="Password here">
            </div>
            <button type="submit" class="btn btn-primary" style="width:100%; margin-top:1rem; display:flex; justify-content:center; align-items:center;">Login</button>
        </form>
        <p style="text-align:center; margin-top:1rem; color:var(--text-secondary); font-size:0.9rem;">
            New user? <a href="register.php" style="color:var(--accent)">Register here</a>
        </p>
    </div>
</body>

</html>